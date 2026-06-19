module cli

import src.core

fn (self &CLI) connect(mut app core.IInit) {
	app.connect('cli', 'get_config_file', self.handler_get_config_file)
	app.connect('cli', 'is_build', self.handler_is_build)
	app.connect('cli', 'is_watch', self.handler_is_watch)
	app.connect('cli', 'is_init', self.handler_is_init)
	app.connect('cli', 'get_input_dir', self.handler_get_input_dir)
	app.connect('cli', 'get_output_dir', self.handler_get_output_dir)
	app.connect('cli', 'get_theme_dir', self.handler_get_theme_dir)
	app.connect('cli', 'get_preset_name', self.handler_get_preset_name)
}

fn (self &CLI) disconnect(mut app core.IFree) {
	app.disconnect('cli', 'get_config_file', self.handler_get_config_file)
	app.disconnect('cli', 'is_build', self.handler_is_build)
	app.disconnect('cli', 'is_watch', self.handler_is_watch)
	app.disconnect('cli', 'is_init', self.handler_is_init)
	app.disconnect('cli', 'get_input_dir', self.handler_get_input_dir)
	app.disconnect('cli', 'get_output_dir', self.handler_get_output_dir)
	app.disconnect('cli', 'get_theme_dir', self.handler_get_theme_dir)
	app.disconnect('cli', 'get_preset_name', self.handler_get_preset_name)
}

// === HANDLERS ===

fn (mut self CLI) handler_get_config_file(data core.IEventData) {
	if data is core.EventGetConfigFile {
		if callback := data.callback {
			callback(self.arguments.config_file())
		}
	}
}

fn (mut self CLI) handler_is_build(data core.IEventData) {
	if data is core.EventIsBuild {
		if callback := data.callback {
			callback(self.arguments.is_build())
		}
	}
}

fn (mut self CLI) handler_is_watch(data core.IEventData) {
	if data is core.EventIsWatch {
		if callback := data.callback {
			callback(self.arguments.is_watch())
		}
	}
}

fn (mut self CLI) handler_is_init(data core.IEventData) {
	if data is core.EventIsInit {
		if callback := data.callback {
			callback(self.arguments.is_init())
		}
	}
}

fn (mut self CLI) handler_get_input_dir(data core.IEventData) {
	if data is core.EventGetInputDir {
		if callback := data.callback {
			callback(self.arguments.input_dir())
		}
	}
}

fn (mut self CLI) handler_get_output_dir(data core.IEventData) {
	if data is core.EventGetOutputDir {
		if callback := data.callback {
			callback(self.arguments.output_dir())
		}
	}
}

fn (mut self CLI) handler_get_theme_dir(data core.IEventData) {
	if data is core.EventGetThemeDir {
		if callback := data.callback {
			callback(self.arguments.theme_dir())
		}
	}
}

fn (mut self CLI) handler_get_preset_name(data core.IEventData) {
	if data is core.EventGetPresetName {
		if callback := data.callback {
			callback(self.arguments.preset_name())
		}
	}
}
