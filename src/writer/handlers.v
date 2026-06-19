module writer

import src.core

fn (self &Writer) connect(mut app core.IInit) {
	app.connect('writer', 'write_all_contents', self.handler_write_all_contents)
	app.connect('writer', 'delete_files', self.handler_delete_files)
}

fn (self &Writer) disconnect(mut app core.IFree) {
	app.disconnect('writer', 'write_all_contents', self.handler_write_all_contents)
	app.disconnect('writer', 'delete_files', self.handler_delete_files)
}

// === HANDLERS ===

fn (self &Writer) handler_write_all_contents(data core.IEventData) {
	if data is core.EventWriteAllContents {
		self.write_all_contents(data.files, data.dir_path)
	}
}

fn (self &Writer) handler_delete_files(data core.IEventData) {
	if data is core.EventDeleteFiles {
		self.delete_files(data.file_paths, data.base_dir)
	}
}
