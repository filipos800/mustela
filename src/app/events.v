module app

import src.core

pub fn (mut self App) connect(branch string, event string, handler core.Handler) {
	self.event_bus.connect(branch, event, handler)
}

pub fn (mut self App) disconnect(branch string, event string, handler core.Handler) {
	self.event_bus.disconnect(branch, event, handler)
}

pub fn (mut self App) emit(branch string, event string, data_option ?core.IEventData) {
	self.event_bus.emit(branch, event, data_option)
}
