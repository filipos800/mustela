module watcher

import os
import time
import src.core

@[heap]
struct Watcher {
mut:
	file_descriptor	 int
	watch_descriptor core.WatchDescriptorType
}

pub fn new() &Watcher {
	file_descriptor := C.inotify_init()
	if file_descriptor < 0 {
		panic('Watcher: inotify initialization failed')
	}

	return &Watcher {
		file_descriptor:  file_descriptor
		watch_descriptor: core.WatchDescriptorType{}
	}
}

fn (mut self Watcher) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("Watcher Init") }
}

fn (mut self Watcher) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("Watcher Free") }

	self.file_descriptor_free()
	self.watch_descriptor.clear()
}

fn (mut self Watcher) file_descriptor_free() {
	if self.file_descriptor > 0 {
		unsafe {
			C.close(self.file_descriptor)
		}
		self.file_descriptor = -1
	}
}

fn (mut self Watcher) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("Watcher Boot") }

	if !core.get_is_watch(mut app) {
		return
	}

	folders := core.get_project_folders(mut app)
	self.run([folders.theme, folders.config, folders.content], mut app)
}

fn (mut self Watcher) run(folder_paths []string, mut app core.IBoot) {
	for path in folder_paths {
		if os.exists(path) {
			self.add_watch(path)
		}
	}

	batch_ch := chan core.StatusFiles{cap: 10}

	spawn watch_worker(mut self, batch_ch)

	core.watch_info_puts("Watching for changes...")

	for {
		select {
			batch := <-batch_ch {
				core.watch_state(batch, mut app)
			}
			500 * time.millisecond { }
		}
	}
}

fn (mut self Watcher) add_watch(path string) {
	full_mask := in_create | in_delete | in_close_write | in_moved_from | in_moved_to
	wd := C.inotify_add_watch(self.file_descriptor, path.str, full_mask)
	if wd >= 0 {
		self.watch_descriptor[wd] = path
		
		items := os.ls(path) or { return }
		for item in items {
			full_path := os.join_path(path, item)
			if os.is_dir(full_path) && !os.is_link(full_path) {
				self.add_watch(full_path)
			}
		}
	}
}
