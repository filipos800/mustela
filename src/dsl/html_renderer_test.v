module dsl

import src.core

fn test_html_rend_heading() {
	mut lexer 		:= lexer_new('# Main\n## Second')
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :="<h1>Main</h1>\n<h2>Second</h2>\n"
	assert html == accept
}

fn test_html_rend_paregraph() {
	mut lexer 		:= lexer_new("Ahoj světe\n
*tučné uvnitř **kurzívy***")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :="<p>Ahoj světe</p>\n" +
	"<p><em>tučné uvnitř <strong>kurzívy</strong></em></p>\n"
	assert html == accept
}

fn test_html_rend_code_block() {
	mut lexer 		:= lexer_new("```ruby\nputs 'Ahoj světe'\n```")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<pre><code class="language-ruby">' +
	'puts &#39;Ahoj světe&#39;</code></pre>\n'
	assert html == accept
}

fn test_html_rend_blockquote() {
	mut lexer 		:= lexer_new("> Ahoj světe\n> *tučné uvnitř **kurzívy***")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<blockquote>
<p>Ahoj světe</p>
<p><em>tučné uvnitř <strong>kurzívy</strong></em></p>
</blockquote>
'
	assert html == accept
}

fn test_html_rend_blockquote_break() {
	mut lexer 		:= lexer_new("> Ahoj světe\n*tučné uvnitř **kurzívy***")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<blockquote>
<p>Ahoj světe</p>
</blockquote>
<p><em>tučné uvnitř <strong>kurzívy</strong></em></p>
'
	assert html == accept
}

fn test_html_rend_horizontal_rule() {
	mut lexer 		:= lexer_new("Ahoj světe\n---")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<p>Ahoj světe</p>
<hr />
'
	assert html == accept
}

fn test_html_rend_list() {
	mut lexer 		:= lexer_new("- too\n- foo")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<ul>
  <li>too</li>
  <li>foo</li>
</ul>
'
	assert html == accept
}

fn test_html_rend_list_number() {
	mut lexer 		:= lexer_new("1. too\n2. foo")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<ol>
  <li value="1">too</li>
  <li value="2">foo</li>
</ol>
'
	assert html == accept
}

fn test_html_rend_list_number_list() {
	mut lexer 		:= lexer_new("1. too\n- too_two\n2. foo")
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	mut tr 				:= template_renderer_new()
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<ol>
  <li value="1">too</li>
</ol>
<ul>
  <li>too_two</li>
</ul>
<ol>
  <li value="2">foo</li>
</ol>
'
	assert html == accept
}

fn test_html_rend_variables() {
	mut lexer 		:= lexer_new('# Můj článek
Ahoj, tento text je v Markdownu.

html do
<div class="author-box">
  Napsal: <strong>@author</strong>
</div>
end')
	tokens 				:= lexer.tokenize()
	mut parser 		:= parser_new(tokens)
	ast 					:= parser.parse()
	// mut html_renderer := html_renderer_new(ast, {'author': 'Filip'})
	mut tr 				:= template_renderer_new()
	theme_data 		:= &core.ThemeData{
    templates: map[string]core.HtmlBlockNode{}
		variables: {'author': 'Filip'}
		dir_path: ''
	}
	tr.set_theme_data(theme_data)
	mut html_renderer := html_renderer_new(ast, mut tr)
	html 					:= html_renderer.render()

	accept :='<h1>Můj článek</h1>
<p>Ahoj, tento text je v Markdownu.</p>
<div class="author-box">
  Napsal: <strong>Filip</strong>
</div>
'
	assert html == accept
}
