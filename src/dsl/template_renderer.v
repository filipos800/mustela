module dsl

import strings
import src.core

@[heap]
struct TemplateRenderer {
mut:
	base_theme    ?&core.ThemeData
	templates     map[string]core.HtmlBlockNode
	variables     map[string]string
	depth         int
	html_renderer &HtmlRenderer
	filename			string
	is_watch			bool
}

fn template_renderer_new() &TemplateRenderer {
	return &TemplateRenderer{
		templates: map[string]core.HtmlBlockNode{}
		variables: map[string]string{}
		depth:     0
		html_renderer: unsafe { nil }
	}
}

fn (mut self TemplateRenderer) reset(filename string, is_watch bool) {
	self.templates.clear()
	self.variables.clear()
	self.depth 		= 0
	self.filename = filename
	self.is_watch = is_watch
}

fn (self &TemplateRenderer) get_theme_data() &core.ThemeData {
	return &core.ThemeData{
		templates: self.templates.clone()
    variables: self.variables.clone()
	}
}

fn (mut self TemplateRenderer) set_theme_data(theme_data ?&core.ThemeData) {
	unsafe { self.base_theme = theme_data }
}

fn (mut self TemplateRenderer) add_templates(document core.Document) {
	for child in document.children {
		if child is core.HtmlBlockNode {
			if child.name != "" && child.name != 'default' {
				self.templates[child.name] = child
			}
		}

		if child is core.MetaNode {
			for k, v in child.data {
				self.variables[k] = v
			}
		}
	}
}

fn (mut self TemplateRenderer) render_block(name string) string {
	mut sb := strings.new_builder(2048)
	self.render_block_to_builder(name, mut sb)
	return sb.str()
}

fn (mut self TemplateRenderer) render_block_to_builder(name string, mut sb strings.Builder) {
	if self.depth > 20 {
		if self.is_watch {
			core.watch_warning_puts('Max recursion depth reached! (Block: "${name}")')
		} else {
			core.warning_puts('Max recursion depth reached! (Block: "${name}")')
		}
		return
	}
	self.depth++

	mut block := self.templates[name] or {
		if base := self.base_theme {
			base.templates[name] or {
				self.depth--
				return
			}
		} else {
			self.depth--
			return
		}
	}

	self.render_inline_nodes(block.children, mut sb)

	self.depth--
}

fn (mut self TemplateRenderer) render_inline_nodes(nodes []core.InlineNode, mut sb strings.Builder) {
	for child in nodes {
		match child {
			core.TextNode {
				sb.write_string(child.text)
			}
			core.VariableNode {
				if child.is_html {
					self.render_block_to_builder(child.name, mut sb)
				} else if child.name == 'view' {
					self.html_renderer.render_to_builder(mut sb)
				} else {
					mut val := self.variables[child.name] or {
						if base := self.base_theme {
							base.variables[child.name] or { "@${child.name}" }
						} else {
							"@${child.name}"
						}
					}
					sb.write_string(val)
				}
			}
			else {}
		}
	}
}

fn (mut self TemplateRenderer) safe_render_inline(nodes []core.InlineNode, mut sb strings.Builder) {
  if self.depth > 20 {
		if self.is_watch {
			core.watch_warning_puts('Infinite recursion detected in @view! (File: ${self.filename})')
		} else {
			core.warning_puts('Infinite recursion detected in @view! (File: ${self.filename})')
		}
    return 
  }

  self.depth++
  self.render_inline_nodes(nodes, mut sb)
  self.depth--
}

fn (self &TemplateRenderer) puts_local_template(template_name string) {
	if self.is_watch {
		core.watch_warning_puts('Local template "${template_name}" defined in Markdown (${self.filename}).' )
	} else {
		core.warning_puts('Local template "${template_name}" defined in Markdown (${self.filename}).' )
	}
}
