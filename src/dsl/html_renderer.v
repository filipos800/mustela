module dsl

import strings
import src.core

@[heap]
struct HtmlRenderer {
mut:
	template_renderer &TemplateRenderer
	variables         map[string]string
pub mut:
	document          ?core.Document
}

fn html_renderer_new(document ?core.Document, mut tr TemplateRenderer) &HtmlRenderer {
	return &HtmlRenderer{
		document: document
		template_renderer: tr
		variables: map[string]string{}
	}
}

fn (mut self HtmlRenderer) reset(document ?core.Document) {
	self.document = document
	self.variables.clear()
}

fn (mut self HtmlRenderer) set_variables(variables map[string]string) {
	self.variables = variables.clone()
}

fn (mut self HtmlRenderer) render() string {
	mut sb := strings.new_builder(2048)
	self.render_to_builder(mut sb)
	return sb.str()
}

fn (mut self HtmlRenderer) render_to_builder(mut sb strings.Builder) {
	if document := self.document {
		for child in document.children {
			self.render_block(child, mut sb)
		}
	}
}

// --- RENDERING BLOKŮ ---

fn (mut self HtmlRenderer) render_block(node core.BlockNode, mut sb strings.Builder) {
	match node {
		core.HeadingNode {
			// Slugify/ID logika zůstává, ale renderujeme inline nody přímo do sb
			sb.write_string('<h${node.level}')
			if self.variables['id_headers'] == 'true' {
				// Tady musíme dočasně získat text pro slug, 
				// ale pro jednoduchost teď zachováme původní logiku
				inner := self.get_inline_text(node.children)
				sb.write_string(' id="${core.slugify(inner)}"')
			}
			sb.write_string('>')
			self.render_inline_list(node.children, mut sb)
			sb.write_string('</h${node.level}>\n')
		}
		core.ParagraphNode {
			if node.children.len > 0 {
				sb.write_string('<p>')
				self.render_inline_list(node.children, mut sb)
				sb.write_string('</p>\n')
			}
		}
		core.BlockquoteNode {
			sb.write_string('<blockquote>\n')
			for child in node.children {
				self.render_block(child, mut sb)
			}
			sb.write_string('</blockquote>\n')
		}
		core.ListNode {
			self.render_list(node, mut sb)
		}
		core.CodeBlockNode {
			lang_class := if node.lang != '' { ' class="language-${node.lang}"' } else { '' }
			sb.write_string('<pre><code$lang_class>')
			sb.write_string(core.html_escape(node.content))
			sb.write_string('</code></pre>\n')
		}
		core.HorizontalRuleNode {
			sb.write_string('<hr />\n')
		}
		core.HtmlBlockNode {
			if node.name != "" && node.name != "default" {
        self.template_renderer.templates[node.name] = node
				self.template_renderer.puts_local_template(node.name)
        return
    	}

			self.template_renderer.safe_render_inline(node.children, mut sb)
		}
		core.ImageBlockNode {
			self.render_image(node.image, true, mut sb)
		}
		else {}
	}
}

fn (mut self HtmlRenderer) render_list(node core.ListNode, mut sb strings.Builder) {
	if node.items.len == 0 { return }
	is_ordered := node.items[0].number > 0
	tag := if is_ordered { 'ol' } else { 'ul' }

	sb.write_string('<$tag>\n')
	for item in node.items {
		val_attr := if item.number > 0 { ' value="${item.number}"' } else { '' }
		sb.write_string('  <li$val_attr>')
		self.render_inline_list(item.children, mut sb)
		sb.write_string('</li>\n')
	}
	sb.write_string('</$tag>\n')
}

// --- RENDERING INLINE ELEMENTŮ ---

fn (mut self HtmlRenderer) render_inline_list(nodes []core.InlineNode, mut sb strings.Builder) {
	for node in nodes {
		self.render_inline(node, mut sb)
	}
}

fn (mut self HtmlRenderer) render_inline(node core.InlineNode, mut sb strings.Builder) {
	match node {
		core.TextNode {
			if node.is_raw { sb.write_string(node.text) }
			else { sb.write_string(core.html_escape(node.text)) }
		}
		core.VariableNode {
			// Pokud narazíme na proměnnou v Markdownu, zkusíme ji najít
			if val := self.variables[node.name] {
				sb.write_string(val)
			} else {
				sb.write_string('@${node.name}')
			}
		}
		core.EmphasisNode {
			sb.write_string('<em>')
			self.render_inline_list(node.children, mut sb)
			sb.write_string('</em>')
		}
		core.StrongNode {
			sb.write_string('<strong>')
			self.render_inline_list(node.children, mut sb)
			sb.write_string('</strong>')
		}
		core.CodeSpanNode {
			sb.write_string('<code>')
			sb.write_string(core.html_escape(node.text))
			sb.write_string('</code>')
		}
		core.LinkNode {
			sb.write_string('<a href="${node.url}">')
			if node.text.len > 0 { self.render_inline_list(node.text, mut sb) }
			else { sb.write_string(node.url) }
			sb.write_string('</a>')
		}
		core.ImageNode {
			self.render_image(node, false, mut sb)
		}
	}
}

fn (mut self HtmlRenderer) render_image(node core.ImageNode, is_block bool, mut sb strings.Builder) {
	alt_plain := self.get_inline_text(node.alt)
	
	if is_block && alt_plain != "" {
		sb.write_string('<figure>\n  <img src="${node.url}" alt="${alt_plain}" loading="lazy">\n  <figcaption>')
		self.render_inline_list(node.alt, mut sb) 
		sb.write_string('</figcaption>\n</figure>\n')
	} else {
		sb.write_string('<img src="${node.url}" alt="${alt_plain}" loading="lazy">')
	}
}

fn (mut self HtmlRenderer) get_inline_text(nodes []core.InlineNode) string {
	mut tmp_sb := strings.new_builder(100)
	for n in nodes {
		match n {
			core.TextNode { 
				tmp_sb.write_string(n.text) 
			}
			core.EmphasisNode, core.StrongNode { 
				tmp_sb.write_string(self.get_inline_text(n.children)) 
			}
			core.LinkNode {
				tmp_sb.write_string(self.get_inline_text(n.text)) 
			}
			core.CodeSpanNode {
				tmp_sb.write_string(n.text)
			}
			else {}
		}
	}
	return tmp_sb.str()
}
