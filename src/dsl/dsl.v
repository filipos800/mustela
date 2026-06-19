module dsl

import src.core

@[heap]
pub struct DSL {
mut:
	app		 ?core.IBoot
	lexer  &Lexer
	parser &Parser
	document_renderer &DocumentRenderer
	template_renderer &TemplateRenderer
}

pub fn new() &DSL {
	return &DSL{
		lexer: lexer_new("")
		parser: parser_new( []Token{} )
		document_renderer: document_renderer_new(none, none)
		template_renderer: template_renderer_new()
	}
}

fn (mut self DSL) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("DSL Init") }

	self.connect(mut app)
}

fn (mut self DSL) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("DSL Free") }

	self.disconnect(mut app)
}

fn (mut self DSL) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("DSL Boot") }

	self.app = app
}

pub fn (mut self DSL) mdmu_to_html(file_mdmu core.FileContent,
	config_data ?core.ConfigData,
	theme_data ?&core.ThemeData,
	mut app core.IBoot) string
{
	// lexer
	self.lexer.reset(file_mdmu.content)
	tokens := self.lexer.tokenize()

	// parser
	self.parser.reset(tokens)
	ast := self.parser.parse()

	// template
	self.template_renderer.reset(file_mdmu.filename, core.get_is_watch(mut app))
	self.template_renderer.set_theme_data(theme_data)

	// html
	self.document_renderer.reset(ast, config_data)
	html, ref_article := self.document_renderer.render_modular(
		mut self.template_renderer, file_mdmu.filename)

	core.article_update(file_mdmu.filename, ref_article, mut app)

	return html
}

pub fn (mut self DSL) mu_to_config(content_mu string) core.ConfigData {
	// lexer
	self.lexer.reset(content_mu)
	tokens := self.lexer.tokenize()

	// parser
	self.parser.reset(tokens)
	ast := self.parser.parse()

	// config options
	config_renderer := config_renderer_new(ast)
	config_data 		:= config_renderer.render()
	
	return config_data
}

pub fn (mut self DSL) mu_to_theme(mu_contents []core.FileContent, mut app core.IBoot) &core.ThemeData {
	self.template_renderer.reset('', core.get_is_watch(mut app))

	for file_content in mu_contents {
		self.template_renderer.filename = file_content.filename

		// lexer
		self.lexer.reset(file_content.content)
		tokens := self.lexer.tokenize()

		// parser
		self.parser.reset(tokens)
		ast := self.parser.parse()

		// template
		self.template_renderer.add_templates(ast)
	}

	return self.template_renderer.get_theme_data()
}
