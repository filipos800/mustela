module dsl

import src.core

fn (self &DSL) connect(mut app core.IInit) {
	app.connect('dsl', 'mdmu_to_html', self.handler_mdmu_to_html)
	app.connect('dsl', 'mu_to_config', self.handler_mu_to_config)
	app.connect('dsl', 'mu_to_theme',  self.handler_mu_to_theme)
}

fn (self &DSL) disconnect(mut app core.IFree) {
	app.disconnect('dsl', 'mdmu_to_html', self.handler_mdmu_to_html)
	app.disconnect('dsl', 'mu_to_config', self.handler_mu_to_config)
	app.disconnect('dsl', 'mu_to_theme',  self.handler_mu_to_theme)
}

// === HANDLERS ===

fn (mut self DSL) handler_mdmu_to_html(data core.IEventData) {
	if data is core.EventMdmuToHtml {
		if callback := data.callback {
			if mut app := self.app {
				html := self.mdmu_to_html(data.file_mdmu, data.config_data, data.theme_data, mut app)
				callback(html)
			}
		}
	}
}

fn (mut self DSL) handler_mu_to_config(data core.IEventData) {
	if data is core.EventMuToConfig {
		if callback := data.callback {
			config_data := self.mu_to_config(data.content_mu)
			callback(config_data)
		}
	}
}

fn (mut self DSL) handler_mu_to_theme(data core.IEventData) {
	if data is core.EventMuToTheme {
		if callback := data.callback {
			if mut app := self.app {
				theme_data := self.mu_to_theme(data.mu_contents, mut app)
				callback(theme_data)
			}
		}
	}
}
