module core

import term
import os
import time

const app_name = 'mustela'
const app_doc_url = 'https://mustela.vercel.app/doc/get-started'

pub fn get_app_name() string {
	return app_name
}

pub fn get_app_doc_url() string {
	return app_doc_url
}

pub fn registry_success_message_puts(project_name string, app_tool string) {
	println('
---------------------------------------------------
  ${get_app_name().to_upper()} PROJECT READY! 🐾
---------------------------------------------------

  1. Start development server:
     cd ${project_name} (if you are not inside)
     $app_tool run dev

  2. Configure your site:
     Edit config/mustela.mu to set your title,
     description and other metadata.

  3. Documentation:
     Visit ${get_app_doc_url()} for more info.

  Happy coding!
---------------------------------------------------
')
}

pub fn vanilla_success_message_puts() {
	println('
---------------------------------------------------
  ${get_app_name().to_upper()} PROJECT READY! 🐾
---------------------------------------------------

  1. Start development:
     ${get_app_name()} watch
     (Note: Open index.html in your browser to see changes.)

  2. Configure your site:
     Edit config/mustela.mu to set your title,
     description and other metadata.

  3. Documentation:
     Visit ${get_app_doc_url()} for more info.

  Happy coding!
---------------------------------------------------
')
}

pub fn info_puts(message string) {
	println(term.blue('[INFO] ') + message)
}

pub fn error_puts(message string) {
	println(term.red('[ERROR] ') + message)
}

pub fn event_puts(message string) {
	println(term.magenta('[EVENT] ') + message)
}

pub fn warning_puts(message string) {
	println(term.yellow('[WARNING] ') + message)
}

pub fn success_puts(message string) {
	println(term.green('[SUCCESS] ') + message)
}

pub fn watch_time() string {
	return time.now().custom_format('h:mm:ss A')
}

pub fn lastmod_date() string {
	return time.now().custom_format('YYYY-MM-DD')
}

pub fn rss_date() string {
	return time.now().custom_format('ddd, DD MMM YYYY HH:mm:ss ZZ')
}

pub fn date_now(date_format string) string {
	return time.now().custom_format(date_format)
}

pub fn watch_warning_puts(message string) {
	time_str := watch_time()
	action 	 := 'WARNING'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.yellow(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'
	
	println(log_line)
}

pub fn watch_delete_puts(message string) {
	time_str := watch_time()
	action 	 := 'DELETE'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.red(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'
	
	println(log_line)
}

pub fn watch_info_puts(message string) {
	time_str := watch_time()
	action 	 := 'INFO'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.blue(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'

	println(log_line)
}

pub fn watch_translate_puts(message string) {
	time_str := watch_time()
	action 	 := 'TRANSLATE'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.magenta(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'

	println(log_line)
}

pub fn watch_create_puts(message string) {
	time_str := watch_time()
	action 	 := 'CREATE'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.green(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'

	println(log_line)
}

pub fn watch_update_puts(message string) {
	time_str := watch_time()
	action 	 := 'UPDATE'

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.cyan(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'

	println(log_line)
}

pub fn watch_build_time_puts(file_count int, build_time time.Duration) {
	time_str := watch_time()
	action 	 := 'BUILD'
	message  := "$file_count files processed in ${build_time.milliseconds()} ms (${build_time.microseconds()} µs)"

	log_line := '${term.gray(time_str)} ' + 
	            '${term.yellow("[" + app_name + "]")} ' + 
	            '${term.magenta(term.bold(action))} ' + 
	            '${term.gray("|")} ' + 
	            '${term.bright_white(message)}'

	println(log_line)
}

pub fn build_time_puts(file_count int, build_time time.Duration) {
	println(term.yellow('--------------------------------------'))
	println(term.cyan('  Mustela Build Finished'))
	println('  Files:   ${file_count}')
	println('  Time:    ${build_time.milliseconds()} ms (${build_time.microseconds()} µs)')
	println(term.yellow('--------------------------------------'))
}

pub fn file_path_witout_extension(filename string) string {
	odl_extension := os.file_ext(filename)
	return filename[..filename.len - odl_extension.len]
}

pub fn change_extension(filename string, extension string) string {
	return file_path_witout_extension(filename) + '.$extension'
}

pub fn slugify(text string) string {
	mut buf := []u8{cap: text.len + 1}
	buf << `s`

	for c in text {
		if (c >= `a` && c <= `z`) || (c >= `0` && c <= `9`) {
			buf << c
		} else if c >= `A` && c <= `Z` {
			buf << c + 32 
		} else {
			if buf.len > 0 && buf.last() != `-` {
				buf << `-`
			}
		}
	}
	
	mut res := buf.bytestr()
	if res.ends_with('-') {
			return res[..res.len - 1]
	}
	return res
}

pub fn select_file_paths(file_paths []string, starts_with string,
	extension ?string, callback ?fn(string)) []string
{
	mut results := []string{}

	for file_path in file_paths {
		have_extension := if ext := extension {
			file_path.ends_with(".$ext")
		} else { true }

		if file_path.starts_with(starts_with) && have_extension {
			results << file_path

			if yield := callback{
				yield(file_path)
			}
		}
	}

	return results
}

pub fn html_escape(input string) string {
	return input.replace_each([
		'&', '&amp;',
		'<', '&lt;',
		'>', '&gt;',
		'"', '&quot;',
		"'", '&#39;'
	])
}

// Loader

pub fn get_content(path string, mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('loader', 'get_content', EventGetContent{
		path: path
		callback: fn [mut result] (content string) {
			result[0] = content
		}
	})

	if app.get_verbose() {
		event_puts('(loader) get_content')
	}

	return result[0]
}

pub fn get_all_contents(dir_path string, extension string, is_info bool, mut app IBoot) []FileContent {
	mut result := [[]FileContent{}]

	app.emit('loader', 'get_all_contents', EventGetAllContents{
		dir_path:  dir_path
		extension: extension
		is_info: 	 is_info
		callback: fn [mut result] (contents []FileContent) {
			result[0] = contents
		}
	})

	if app.get_verbose() && result[0].len > 0 {
		unsafe {
			result_ptr := voidptr(&result[0][0])
			event_puts('(loader) get_all_contents | size: ${result[0].len} | ptr: ${result_ptr}')
		}
	}

	return result[0]
}

pub fn get_file_contents(file_paths []string, folder_path string, mut app IBoot) []FileContent {
	mut result := [[]FileContent{}]

	app.emit('loader', 'get_file_contents', EventGetFileContents{
		file_paths:  file_paths
		folder_path: folder_path
		callback: 	fn [mut result] (contents []FileContent) {
			result[0] = contents
		}
	})

	if app.get_verbose() && result[0].len > 0 {
		unsafe {
			result_ptr := voidptr(&result[0][0])
			event_puts('(loader) get_file_contents | size: ${result[0].len} | ptr: ${result_ptr}')
		}
	}

	return result[0]
}

// CLI

pub fn get_config_file(mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('cli', 'get_config_file', EventGetConfigFile{
		callback: fn [mut result] (path string) {
			result[0] = path
		}
	})

	if app.get_verbose() {
		event_puts('(cli) get_config_file')
	}

	return result[0]
}

pub fn get_is_build(mut app IBoot) bool {
	mut result := [false]  // poor pointer

	app.emit('cli', 'is_build', EventIsBuild{
		callback: fn [mut result] (is_build bool) {
			result[0] = is_build
		}
	})

	if app.get_verbose() {
		event_puts('(cli) is_build')
	}

	return result[0]
}

pub fn get_is_watch(mut app IBoot) bool {
	mut result := [false]  // poor pointer

	app.emit('cli', 'is_watch', EventIsWatch{
		callback: fn [mut result] (is_watch bool) {
			result[0] = is_watch
		}
	})

	if app.get_verbose() {
		event_puts('(cli) is_watch')
	}

	return result[0]
}

pub fn get_is_init(mut app IBoot) bool {
	mut result := [false]  // poor pointer

	app.emit('cli', 'is_init', EventIsInit{
		callback: fn [mut result] (is_init bool) {
			result[0] = is_init
		}
	})

	if app.get_verbose() {
		event_puts('(cli) is_init')
	}

	return result[0]
}

pub fn get_input_dir(mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('cli', 'get_input_dir', EventGetInputDir{
		callback: fn [mut result] (path string) {
			result[0] = path
		}
	})

	if app.get_verbose() {
		event_puts('(cli) get_input_dir')
	}

	return result[0]
}

pub fn get_output_dir(mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('cli', 'get_output_dir', EventGetOutputDir{
		callback: fn [mut result] (path string) {
			result[0] = path
		}
	})

	if app.get_verbose() {
		event_puts('(cli) get_output_dir')
	}

	return result[0]
}

pub fn get_theme_dir(mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('cli', 'get_theme_dir', EventGetThemeDir{
		callback: fn [mut result] (path string) {
			result[0] = path
		}
	})

	if app.get_verbose() {
		event_puts('(cli) get_theme_dir')
	}

	return result[0]
}

pub fn get_preset_name(mut app IBoot) string {
	mut result := ['']  // poor pointer

	app.emit('cli', 'get_preset_name', EventGetPresetName{
		callback: fn [mut result] (name string) {
			result[0] = name
		}
	})

	if app.get_verbose() {
		event_puts('(cli) get_preset_name')
	}

	return result[0]
}


// DSL

pub fn get_mu_config(content_mu string, mut app IBoot) ?ConfigData
{
	mut result := [ ConfigData{} ]  // poor pointer

	app.emit('dsl', 'mu_to_config', EventMuToConfig{
		content_mu: content_mu
		callback: fn [mut result] (config_data ConfigData) {
			result[0] = config_data
		}
	})

	if app.get_verbose() {
		event_puts('(dsl) mu_to_config')
	}

	return result[0]
}

pub fn get_mu_theme(mu_contents []FileContent, mut app IBoot) ?&ThemeData
{
	mut result := [ ?&ThemeData(none) ]  // poor pointer

	unsafe {
		app.emit('dsl', 'mu_to_theme', EventMuToTheme{
			mu_contents: mu_contents
			callback: fn [mut result] (theme_data &ThemeData) {
				result[0] = theme_data
			}
		})
	}

	if app.get_verbose() {
		event_puts('(dsl) mu_to_theme')
	}

	return result[0]
}

pub fn get_mdmu_to_html(file_mdmu FileContent, config_data ?ConfigData, theme_data ?&ThemeData, mut app IBoot) string
{
	mut result := ['']  // poor pointer

	unsafe {
		app.emit('dsl', 'mdmu_to_html', EventMdmuToHtml{
			file_mdmu:  file_mdmu
			config_data: config_data
			theme_data:  theme_data
			callback: fn [mut result] (content_html string) {
				result[0] = content_html
			}
		})
	}

	if app.get_verbose() {
		event_puts('(dsl) mdmu_to_html')
	}

	return result[0]
}

// Writer

pub fn write_all_contents(files []FileContent, dir_path string, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(writer) write_all_contents')
	}

	app.emit('writer', 'write_all_contents', EventWriteAllContents{
		files: files
		dir_path: dir_path
	})
}

pub fn delete_files(file_paths []string, base_dir string, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(writer) delete_files')
	}

	app.emit('writer', 'delete_files', EventDeleteFiles{
		base_dir: 	base_dir
		file_paths: file_paths
	})
}

// Project

pub fn get_project_folders(mut app IBoot) ProjectFolderPaths {
	mut result := [ ProjectFolderPaths{} ]  // poor pointer

	app.emit('project', 'get_project_folders', EventGetProjectFolders{
		callback: fn [mut result] (dir_path ProjectFolderPaths) {
			result[0] = dir_path
		}
	})

	if app.get_verbose() {
		event_puts('(project) get_project_folders')
	}

	return result[0]
}

pub fn watch_state(files StatusFiles, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(project) watch_state')
	}

	app.emit('project', 'watch_state', EventWatchState{
		files: files
	})
}

// FeedManager

pub fn article_update(file_path string, article &Article, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(feed_manager) article_update')
	}

	app.emit('feed_manager', 'article_update', EventArticleUpdate{
		file_path: file_path
		article: 	 article
	})
}

pub fn article_remove(file_path string, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(feed_manager) article_remove')
	}

	app.emit('feed_manager', 'article_remove', EventArticleRemove{
		file_path: file_path
	})
}

pub fn feed_generate(states FeedStates, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(feed_manager) feed_generate')
	}

	app.emit('feed_manager', 'feed_generate', EventFeedGenerate{
		states: states
	})
}

// Registry

pub fn sync_preset(preset_name string, mut app IBoot) {
	if app.get_verbose() {
		event_puts('(registry) sync_preset')
	}

	app.emit('registry', 'sync_preset', EventSyncPreset{
		preset_name: preset_name
	})
}
