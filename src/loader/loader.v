module loader

import os
import src.core

@[heap]
struct Loader {
mut:
	is_verbose bool
}

pub fn new() &Loader {
	return &Loader{}
}

fn (mut self Loader) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("Loader Init") }

	self.is_verbose = app.get_verbose()

	self.connect(mut app)
}

fn (mut self Loader) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("Loader Free") }

	self.disconnect(mut app)
}

fn (mut self Loader) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("Loader Boot") }
}

pub fn (self &Loader) get_content(path string) string {
	if !os.exists(path) {
		if self.is_verbose {
			core.warning_puts("The file '$path' does not exist.")
		}
		return ''
	}

	return os.read_file(path) or { '' }
}

pub fn (self &Loader) get_all_contents(dir_path string, extension string, is_info bool) []core.FileContent {
	if !os.exists(dir_path) {
		if self.is_verbose || is_info {
			core.error_puts('Directory "$dir_path" does not exist.')
		}
		return []core.FileContent{}
	}

	filtered_files := os.walk_ext(dir_path, extension, os.WalkParams{})

	ch := chan core.FileContent{cap: filtered_files.len}
	for file in filtered_files {
		go fn (path string, dir_path_len int, c chan core.FileContent) {
			content := os.read_file(path) or { "" }
			filename := os.join_path('', path[dir_path_len..])

			c <- core.FileContent{
				filename: filename
				content: content
			}
		}(file, dir_path.len, ch)
	}

	mut results := []core.FileContent{}
	for _ in 0 .. filtered_files.len {
		results << <-ch
	}
 
	if self.is_verbose && results.len > 0 {
		unsafe {
			result_ptr := voidptr(&results[0])
			core.info_puts('Parallelly loaded ${results.len} files from $dir_path | start_ptr: $result_ptr')
		}
	}

	return results
}

pub fn (self &Loader) get_file_contents(file_paths []string, dir_path ?string) []core.FileContent {
	if file_paths.len == 0 {
		return []core.FileContent{}
	}

	ch := chan core.FileContent{cap: file_paths.len}

	mut dir_path_len := 0
	if path := dir_path {
		dir_path_len = path.len
	}

	for path in file_paths {
		go fn (p string, dir_path_len int, c chan core.FileContent) {
			content := os.read_file(p) or { '' }
			c <- core.FileContent{
				filename: os.join_path('', p[dir_path_len..])
				content:  content
			}
		}(path, dir_path_len, ch)
	}

	mut results := []core.FileContent{}
	for _ in 0 .. file_paths.len {
		results << <-ch
	}

	if self.is_verbose && results.len > 0 {
		unsafe {
			result_ptr := voidptr(&results[0])
			core.info_puts('Parallelly loaded ${results.len} specific files | start_ptr: $result_ptr')
		}
	}

	return results
}
