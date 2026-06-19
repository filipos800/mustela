module writer

import os
import src.core

@[heap]
struct Writer {
mut:
	is_verbose bool
}

pub fn new() &Writer {
	return &Writer{}
}

fn (mut self Writer) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("Writer Init") }

	self.is_verbose = app.get_verbose()

	self.connect(mut app)
}

fn (mut self Writer) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("Writer Free") }

	self.disconnect(mut app)
}

fn (mut self Writer) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("Writer Boot") }
}

fn (self &Writer) write_all_contents(files []core.FileContent, dir_path string) {
	if files.len == 0 {
		core.warning_puts('No files to write.')
		return
	}

	mut created_dirs := map[string]bool{}
	for f in files {
		full_file_path := os.join_path(dir_path, f.filename)
		d := os.dir(full_file_path)
		if d !in created_dirs {
			os.mkdir_all(d) or {
				core.error_puts('Could not pre-create directory $d: $err')
			}
			created_dirs[d] = true
		}
	}

	jobs := chan core.FileContent{cap: files.len}
	finished := chan bool{cap: files.len}

	mut num_workers := 32
	if files.len < num_workers {
		num_workers = files.len
	}

	for _ in 0 .. num_workers {
		go fn (jobs chan core.FileContent, finished chan bool, root_dir string) {
			for {
				f := <-jobs or { 
					break 
				}
				
				file_path := os.join_path(root_dir, f.filename)
				os.write_file(file_path, f.content) or {
					core.error_puts('Failed to write ${file_path}: ${err}')
					finished <- false
					continue
				}
				finished <- true
			}
		}(jobs, finished, dir_path)
	}

	for f in files {
		jobs <- f
	}
	jobs.close()

	for _ in 0 .. files.len {
    <-finished
	}

	if self.is_verbose {
		if files.len > 0 {
			unsafe {
				result_ptr := voidptr(&files[0])
				core.info_puts('Parallelly written ${files.len} files to $dir_path | ptr: $result_ptr')
			}
		}

		core.success_puts('Successfully written ${files.len} files to disk.')
	}
}

pub fn (self &Writer) delete_files(file_paths []string, base_dir string) {
	if file_paths.len == 0 {
		return
	}

	for path in file_paths {
		if os.exists(path) {
			os.rm(path) or {
				core.error_puts('Failed to delete file: $path | Error: $err')
				continue
			}
			if self.is_verbose {
				core.info_puts('Deleted file: $path')
			}

			self.remove_empty_parents(os.dir(path), base_dir)
		} else {
			if self.is_verbose {
				core.warning_puts('File to delete not found: $path')
			}
		}
	}

	if self.is_verbose {
		core.info_puts('Cleanup finished: ${file_paths.len} paths processed.')
	}
}

fn (self &Writer) remove_empty_parents(dir_path string, base_dir string) {
	if !dir_path.starts_with(base_dir) || !os.is_dir(dir_path) {
		return
	}

	entries := os.ls(dir_path) or { return }

	if entries.len == 0 {
		os.rmdir(dir_path) or { return }

		if self.is_verbose {
			core.info_puts('Removed empty directory: $dir_path')
		}

		parent := os.dir(dir_path)
		self.remove_empty_parents(parent, base_dir)
	}
}
