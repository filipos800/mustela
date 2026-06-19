module project

import src.core

fn (self &Project) connect(mut app core.IInit) {
	app.connect('project', 'get_project_folders', self.handler_get_project_folders)
	app.connect('project', 'watch_state', self.handler_watch_state)
}

fn (self &Project) disconnect(mut app core.IFree) {
	app.disconnect('project', 'get_project_folders', self.handler_get_project_folders)
	app.disconnect('project', 'watch_state', self.handler_watch_state)
}

// === HANDLERS ===

fn (mut self Project) handler_get_project_folders(data core.IEventData) {
	if data is core.EventGetProjectFolders {
		if callback := data.callback {
			if mut app := self.app {
				folders := self.get_project_folders(mut app)
				callback(folders)
			}
		}
	}
}

fn (mut self Project) handler_watch_state(data core.IEventData) {
	if data is core.EventWatchState {
		if mut app := self.app {
			self.watch_state(data.files, mut app)
		}
	}
}
