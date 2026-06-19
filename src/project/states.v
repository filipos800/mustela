module project

import time
import os
import src.core

fn (mut self Project) init_state(mut app core.IBoot) {
	is_init := core.get_is_init(mut app)
	if !is_init {
		return
	}

	preset_name := core.get_preset_name(mut app)
	match preset_name {
		'vanilla' {
			self.new_workspace_puts()
			self.init_vanilla_state(mut app)
			self.workspace_initialized_puts(preset_name)
			core.vanilla_success_message_puts()
		}
		'vite' {
			core.sync_preset(preset_name, mut app)
		}
		else { }
	}
}

fn (mut self Project) init_vanilla_state(mut app core.IBoot) {
	if app.get_verbose() {
		core.info_puts('Invoking init_vanilla_state')
	}

	theme_data := self.get_theme(mut app)

	if td := theme_data {
		input_dir := core.get_input_dir(mut app)
		output_dir := core.get_output_dir(mut app)
		config_file_path := core.get_config_file(mut app)

		preset_files := core.get_preset_vanilla_files(input_dir,
			output_dir, config_file_path, td.dir_path, app.get_verbose())
		core.write_all_contents(preset_files.files, '', mut app)
	}
}

fn (mut self Project) build_state(mut app core.IBoot) {
	is_watch := core.get_is_watch(mut app)

	if !core.get_is_build(mut app) && !is_watch {
		return
	}

	stopwatch := time.new_stopwatch()

	input_dir 		:= core.get_input_dir(mut app)

	if !is_watch {
		core.info_puts('Building from ${input_dir}...')
	}

	md_contents 	:= core.get_all_contents(input_dir, 'md', true, mut app)
	html_contents := self.get_html_contents(md_contents, mut app)
	output_dir		:= core.get_output_dir(mut app)

	core.write_all_contents(html_contents, output_dir, mut app)
	self.emit_feed_generate(mut app)

	build_time := stopwatch.elapsed()

	if is_watch {
		core.watch_build_time_puts(html_contents.len, build_time)
	} else {
		core.build_time_puts(html_contents.len, build_time)
	}
}

fn (mut self Project) watch_state(files core.StatusFiles, mut app core.IBoot) {
	if files.created.len == 0 && files.written.len == 0 && files.deleted.len == 0 {
		return
	}

	folders := self.get_project_folders(mut app)
	if folders.theme == '' || folders.config == '' || folders.content == ''
	{
		return
	}

	//Created
	if files.created.len > 0 {
		self.watch_content_state(files.created, folders.content, core.FileState.create, mut app)
		self.watch_theme_state(files.created, folders.theme, core.FileState.create, mut app)
		self.watch_config_state(files.created, core.FileState.create, mut app)
	}

	// Written
	if files.written.len > 0 {
		self.watch_content_state(files.written, folders.content, core.FileState.write, mut app)
		self.watch_theme_state(files.written, folders.theme, core.FileState.write, mut app)
		self.watch_config_state(files.written, core.FileState.write, mut app)
	}

	// Deleted
	if files.deleted.len > 0 {
		self.watch_content_deleted_state(files.deleted, folders.content, mut app)
		self.watch_theme_state(files.deleted, folders.theme, core.FileState.delete, mut app)
		self.watch_config_state(files.deleted, core.FileState.delete, mut app)
	}
}

fn (mut self Project) watch_config_state(files_paths []string,
	type_puts core.FileState, mut app core.IBoot)
{
	folder_path_with_file := core.get_config_file(mut app)
	config_paths := core.select_file_paths(files_paths, folder_path_with_file, none,
		fn [type_puts] (file_path string)
		{
			match type_puts {
				.create {
					core.watch_create_puts(file_path)
				}
				.write {
					core.watch_update_puts(file_path)
				}
				.delete {
					core.watch_delete_puts(file_path)
				}
				else { }
			}
		})
	
	if config_paths.len > 0 {
		self.config_data = none
		self.theme_data  = none
		self.build_state(mut app)
	}
}

fn (mut self Project) watch_theme_state(files_paths []string, folder_path string,
	type_puts core.FileState, mut app core.IBoot)
{
	theme_paths := core.select_file_paths(files_paths, folder_path, 'mu',
		fn [type_puts] (file_path string)
		{
			match type_puts {
				.create {
					core.watch_create_puts(file_path)
				}
				.write {
					core.watch_update_puts(file_path)
				}
				.delete {
					core.watch_delete_puts(file_path)
				}
				else { }
			}
		})
	
	if theme_paths.len > 0 {
		self.theme_data = none
		self.build_state(mut app)
	}
}

fn (mut self Project) watch_content_state(file_paths []string, folder_path string,
	type_puts core.FileState, mut app core.IBoot)
{
	output_dir := core.get_output_dir(mut app)
	if output_dir == ''
	{
		return
	}

	content_paths := core.select_file_paths(file_paths, folder_path,
		'md', fn [type_puts] (file_path string)
	{
		match type_puts {
			.create { core.watch_create_puts(file_path) }
			.write  { core.watch_translate_puts(file_path) }
			else { }
		}
	})
	md_contents := core.get_file_contents(content_paths, folder_path, mut app)

	if md_contents.len > 0 {
		html_contents := self.get_html_contents(md_contents, mut app)
		core.write_all_contents(html_contents, output_dir, mut app)
		self.emit_feed_generate(mut app)
	}
}

fn (mut self Project) watch_content_deleted_state(
	file_paths []string, folder_path string, mut app core.IBoot)
{
	output_dir := core.get_output_dir(mut app)
	if output_dir == ''
	{
		return
	}

	mut delete_content_paths := []string{}

	for file_path in file_paths {
		if file_path.starts_with(folder_path) && file_path.ends_with(".md") {
			file_path_without_dir := file_path[folder_path.len..]
			fix_path_without_dir	:= os.join_path('', file_path_without_dir)

			core.article_remove(fix_path_without_dir, mut app)

			path_file_without_ext := core.file_path_witout_extension(fix_path_without_dir)
			delete_content_paths << os.join_path(output_dir, '${path_file_without_ext}.html')

			core.watch_delete_puts(file_path)
		}
	}

	if delete_content_paths.len > 0 {
		core.delete_files(delete_content_paths, output_dir, mut app)
		self.emit_feed_generate(mut app)
	}
}
