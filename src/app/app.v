module app

import src.core
import src.events

@[heap]
pub struct App {
mut:
	modules []core.IModule
	event_bus &events.EventBus
	is_verbose bool
}

pub fn new() &App {
	ref_app := &App{
		modules: 	 []core.IModule{}
		event_bus: events.new_event_bus()
	}
	ref_app.signal_handles()

	return ref_app
}

fn (self &App) get_verbose() bool {
	return self.is_verbose
}

fn (mut self App) set_verbose(value bool) {
	self.is_verbose = value
}

pub fn (self &App) version() string {
	return "1.0.0-stable"
}

pub fn (mut self App) add(mut mod core.IModule) {
	self.modules << mod
}

pub fn (mut self App) module_run() {
	self.module_init()
	self.module_boot()
}

pub fn (mut self App) module_free() {
	for mut mod in self.modules.reverse() {
		mod.module_free(mut self)
	}
}

fn (mut self App) module_init() {
	for mut mod in self.modules {
		mod.module_init(mut self)
	}
}

fn (mut self App) module_boot() {
	for mut mod in self.modules {
		mod.module_boot(mut self)
	}
}
