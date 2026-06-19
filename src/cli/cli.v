module cli

import os
import src.core

@[heap]
struct CLI {
mut:
	arguments &Arguments
}

pub fn new(version string) &CLI {
	return &CLI{
		arguments: new_arguments(os.args, version)
	}
}

fn (mut self CLI) module_init(mut app core.IInit) {
	if self.arguments.is_verbose() { core.info_puts("CLI Init") }
	app.set_verbose( self.arguments.is_verbose() )

	self.connect(mut app)
}

fn (mut self CLI) module_free(mut app core.IFree) {
	if self.arguments.is_verbose() { core.info_puts("CLI Free") }

	self.disconnect(mut app)
}

fn (mut self CLI) module_boot(mut app core.IBoot) {
	if self.arguments.is_verbose() { core.info_puts("CLI Boot") }
}
