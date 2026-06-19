module registry

import src.core

fn (self &Registry) connect(mut app core.IInit) {
	app.connect('registry', 'sync_preset', self.handler_sync_preset)
}

fn (self &Registry) disconnect(mut app core.IFree) {
	app.disconnect('registry', 'sync_preset', self.handler_sync_preset)
}

// === HANDLERS ===

fn (mut self Registry) handler_sync_preset(data core.IEventData) {
	if data is core.EventSyncPreset {
		self.sync_preset(data.preset_name)
	}
}
