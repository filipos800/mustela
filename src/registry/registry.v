module registry

import net
import net.http
import os
import compress.szip
import src.core

@[heap]
struct Registry {
	cache_path string
	is_online  bool
}

pub fn new() &Registry {
	return &Registry{
		cache_path: os.join_path(os.cache_dir(), core.get_app_name())
	}
}

fn (mut self Registry) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("Registry Init") }

	self.connect(mut app)
}

fn (mut self Registry) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("Registry Free") }

	self.disconnect(mut app)
}

fn (mut self Registry) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("Registry Boot") }

	os.mkdir_all(self.cache_path) or {
    core.error_puts("Could not create cache directory: $self.cache_path")
  }
}

pub fn (mut self Registry) sync_preset(name string) {
  url := 'https://mustela.vercel.app/presets/${name}.zip'

  core.info_puts('Registry: Syncing preset "$name" from Vercel CDN')

  if _ := net.dial_tcp('vercel.com:443') {
    self.full_sync_preset(name, url)
  } else {
    core.info_puts('Registry: You are offline.')
    self.try_offline_sync(name)
    return
  }
}

pub fn (mut self Registry) full_sync_preset(name string, url string) {
	resp := http.fetch(http.FetchConfig{ 
		url: url, 
		method: .head
	}) or {
		core.error_puts('Registry: Network unreachable (Timeout). Switching to offline mode...')
		self.try_offline_sync(name)
		return
	}

	etag := resp.header.get(.etag) or { '' }
	cache_file := os.join_path(self.cache_path, '${name}.zip')

	if os.exists(cache_file) && self.verify_cache(name, etag) {
		core.info_puts('Registry: Cache hit. No download needed.')
	} else {
		core.info_puts('Registry: Local cache is outdated or missing.')
		self.download_preset(url, cache_file) or { core.error_puts(err.str()) }
		self.update_etag(name, etag) or { core.error_puts(err.str()) }
		core.info_puts('Registry: Preset "$name" synchronized successfully.')
	}

	self.extract_preset(name) or {
		core.error_puts(err.str())
		return
	}
	project_name, app_tool := self.deploy(name) or {
		core.error_puts(err.str())
		'', ''
	}
	core.registry_success_message_puts(project_name, app_tool)
}

fn (mut self Registry) try_offline_sync(name string) {
	cache_file := os.join_path(self.cache_path, '${name}.zip')

	if os.exists(cache_file) {
		core.info_puts('Registry: Offline mode - using existing cache for "$name".')
		self.extract_preset(name) or {
			core.error_puts(err.str())
			return
		}
		project_name, app_tool := self.deploy(name) or {
			core.error_puts(err.str())
			'', ''
		}
		core.registry_success_message_puts(project_name, app_tool)
	} else {
		core.error_puts('Registry: No internet connection and no local cache found for "$name".')
	}
}

fn (self &Registry) verify_cache(name string, remote_etag string) bool {
	etag_path := os.join_path(self.cache_path, '${name}.etag')

	if !os.exists(etag_path) {
		return false
	}

	local_etag := os.read_file(etag_path) or { return false }
	return remote_etag.trim('"') == local_etag.trim('"')
}

fn (self Registry) update_etag(name string, etag string) ! {
	etag_path := os.join_path(self.cache_path, '${name}.etag')
	os.write_file(etag_path, etag.trim('"')) or {
		return error('Failed to write ${self.cache_path}: ${err}')
	}
}

fn (self &Registry) download_preset(url string, cache_file string) ! {
	core.info_puts('Registry: Downloading preset from ${url}...')

	req := http.Request{
    url: url
    method: .get
    user_agent: 'Mustela-Registry-Client'
	}

	resp := req.do() or {
		return error('Registry: Failed to connect to GitHub. Check your internet.')
	}

	if resp.status_code != 200 {
		return error('Registry: Server returned status ${resp.status_code}. (Preset might not exist)')
	}

	os.write_file_array(cache_file, resp.body.bytes()) or {
		return error('Registry: Failed to write to cache file $cache_file')
	}

	core.info_puts('Registry: Download complete and saved to cache.')
}

fn (self &Registry) extract_preset(name string) ! {
	zip_path := os.join_path(self.cache_path, '${name}.zip')
	extract_dir := os.join_path(self.cache_path, 'extracted', name)

	os.mkdir_all(extract_dir)!

	core.info_puts('Registry: Extracting ${name}...')
	
	szip.extract_zip_to_dir(zip_path, extract_dir) or {
		return error('Registry: Failed to unzip $name: $err')
	}
}

fn (self &Registry) deploy(name string) !(string, string) {
	extract_dir := os.join_path(self.cache_path, 'extracted', name)
	source_path := os.join_path(extract_dir, 'files')
	target_path := os.getwd()

	if !os.exists(source_path) {
			return error('Registry: Source files not found at $source_path')
	}
	core.info_puts('Registry: Deploying preset "$name" to $target_path')

	items := os.ls(source_path)!
	
	for item in items {
		src := os.join_path(source_path, item)
		dest := os.join_path(target_path, item)
		
		if os.is_dir(src) {
			os.cp_all(src, dest, true)!
		} else {
			os.cp(src, dest)!
		}
	}

	os.rmdir_all(extract_dir) or { 
		core.info_puts('Registry: Note - could not cleanup extract dir') 
	}

	project_name := os.file_name(target_path)
	files_to_patch := ['package.json', 'config/mustela.mu']

	for file_name in files_to_patch {
		path := os.join_path(target_path, file_name)
		if os.exists(path) {
			mut content := os.read_file(path) or { continue }
			
			if content.contains('{{PROJECT_NAME}}') {
				content = content.replace('{{PROJECT_NAME}}', project_name)
				os.write_file(path, content) or {
					core.error_puts('Registry: Could not patch $file_name')
					continue
				}
				core.info_puts('Registry: Patched $file_name (Project: $project_name)')
			}
		}
	}

	app_tool := self.install_dependencies()
	return project_name, app_tool
}

fn (self &Registry) install_dependencies() string {
	core.info_puts('Registry: Installing dependencies...')
	
	mut app_tool := 'npm'
	mut install_cmd := '$app_tool install'

	if os.exists_in_system_path('bun') {
		app_tool = 'bun'
		install_cmd = '$app_tool install'
	}

	core.info_puts('Registry: Executing "$install_cmd"...')
	
	result := os.execute(install_cmd)
	
	if result.exit_code == 0 {
		core.info_puts('Registry: Dependencies installed successfully.')
	} else {
		core.error_puts('Registry: Failed to install dependencies. Please run "$install_cmd" manually.')
		if result.output.len > 0 {
			println(result.output)
		}
	}

	return app_tool
}
