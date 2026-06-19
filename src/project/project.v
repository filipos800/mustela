module project

import os
import src.core

@[heap]
struct Project {
mut:
	config_data ?core.ConfigData
	theme_data	?&core.ThemeData
	app ?core.IBoot
}

pub fn new() &Project {
	return &Project{}
}

fn (mut self Project) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("Project Init") }

	self.connect(mut app)
}

fn (mut self Project) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("Project Free") }

	self.disconnect(mut app)
}

fn (mut self Project) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("Project Boot") }
	self.app = app

	self.init_state(mut app)
	self.build_state(mut app)
}

fn (mut self Project) get_config_data(mut app core.IBoot) ?core.ConfigData {
	if config_data := self.config_data {
		return config_data
	} else {
		config_path := core.get_config_file(mut app)
		content_mu  := core.get_content(config_path, mut app)
		config_data := core.get_mu_config(content_mu, mut app)

		self.config_data = config_data
		return config_data
	}
}

fn (mut self Project) get_theme(mut app core.IBoot) ?&core.ThemeData {
	mut default_dir_path := ""

	if theme := self.theme_data {
		return theme
	} else {
		if config_data 	:= self.get_config_data(mut app) {
			theme_dir 		:= core.get_theme_dir(mut app)
			theme 				:= config_data.theme
			default_dir 	:= os.join_path(theme_dir, theme)
			content_files := core.get_all_contents(default_dir, '.mu', false, mut app)
			default_dir_path = default_dir

			if content_files.len > 0 {
				mut theme_data := core.get_mu_theme(content_files, mut app)
				if mut td := theme_data {
					td.dir_path = default_dir
				}

				self.theme_data = theme_data
				return theme_data
			}
		}

		return core.get_default_theme_data(default_dir_path, app.get_verbose())
	}
}

fn (mut self Project) get_html_contents(
	md_contents []core.FileContent,
	mut app core.IBoot) []core.FileContent
{
	mut html_files := []core.FileContent{}
	config_data 	 := self.get_config_data(mut app)
	theme_data 		 := self.get_theme(mut app)
	is_watch 			 := core.get_is_watch(mut app)

	for md_content in md_contents {
		content_html := core.get_mdmu_to_html(md_content, config_data, theme_data, mut app)
		html_files << core.FileContent{
			filename: core.change_extension(md_content.filename, 'html')
			content: content_html
		}

		if content_html == '' {
			info_text := "${md_content.filename}: Template mismatch! Check 'index' and set relevant html block for viewing."
			if is_watch {
				core.watch_warning_puts(info_text)
			} else {
				core.warning_puts(info_text)
			}
		}
	}
	
	if app.get_verbose() && html_files.len > 0 {
		unsafe {
			result_ptr := voidptr(&html_files[0])
			core.info_puts('(project) get_html_contents | size: ${html_files.len} | start_ptr: ${result_ptr}')
		}
	}

	return html_files
}

fn (mut self Project) get_project_folders(mut app core.IBoot) core.ProjectFolderPaths {
	if theme := self.get_theme(mut app) {
		theme_path	:= theme.dir_path
		config_path := os.dir(core.get_config_file(mut app))
		content_dir := core.get_input_dir(mut app)

		return core.ProjectFolderPaths{
			theme: 	 theme_path
			config:	 config_path
			content: content_dir
		}
	}

	return core.ProjectFolderPaths{}
}

fn (mut self Project) emit_feed_generate(mut app core.IBoot) {
	config_date := self.get_config_data(mut app)

	if cd := config_date {
		feed_states := core.FeedStates{
			is_generate_rss: 		 cd.generate_rss
			is_generate_sitemap: cd.generate_sitemap
			is_generate_robots:	 cd.generate_robots
			is_generate_json:		 cd.generate_json

			title: 			 cd.title
			description: cd.description
			base_url: 	 cd.base_url
			output_dir:	 core.get_output_dir(mut app)
		}
		core.feed_generate(feed_states, mut app)
	}
}

fn (mut self Project) new_workspace_puts() {
	core.info_puts('Creating new workspace...')
}

fn (mut self Project) workspace_initialized_puts(preset_name string) {
	core.success_puts('Workspace initialized ($preset_name preset).')
}
