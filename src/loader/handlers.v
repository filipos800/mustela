module loader

import src.core

fn (self &Loader) connect(mut app core.IInit) {
	app.connect('loader', 'get_content', self.handler_get_content)
	app.connect('loader', 'get_all_contents', self.handler_get_all_contents)
	app.connect('loader', 'get_file_contents', self.handler_get_file_contents)
}

fn (self &Loader) disconnect(mut app core.IFree) {
	app.disconnect('loader', 'get_content', self.handler_get_content)
	app.disconnect('loader', 'get_all_contents', self.handler_get_all_contents)
	app.disconnect('loader', 'get_file_contents', self.handler_get_file_contents)
}

// === HANDLERS ===

fn (mut self Loader) handler_get_content(data core.IEventData) {
	if data is core.EventGetContent {
		if callback := data.callback {
			content := self.get_content(data.path)
			callback(content)
		}
	}
}

fn (mut self Loader) handler_get_all_contents(data core.IEventData) {
	if data is core.EventGetAllContents {
		if callback := data.callback {
			contents := self.get_all_contents(data.dir_path, data.extension, data.is_info)
			callback(contents)
		}
	}
}

fn (mut self Loader) handler_get_file_contents(data core.IEventData) {
	if data is core.EventGetFileContents {
		if callback := data.callback {
			contents := self.get_file_contents(data.file_paths, data.folder_path)
			callback(contents)
		}
	}
}
