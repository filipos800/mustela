module dsl

fn test_token() {
	test   := heading_token(1)
	accept := heading_token(1)

	assert test == accept
}

fn test_meta_block() {
	mut lexer := lexer_new('meta do
  lang: "en"
  title: "Hello"
end')

	tokens := lexer.tokenize()

	accept := [
		meta_open_token()

		meta_key_token("lang")
		meta_value_token("en")

		meta_key_token("title")
		meta_value_token("Hello")

		meta_close_token()
	]

	assert tokens == accept
}

fn test_config_block() {
	mut lexer := lexer_new('config do
  lang: "en"
  title: "Hello"
end')

	tokens := lexer.tokenize()

	accept := [
		config_open_token()

		meta_key_token("lang")
		meta_value_token("en")

		meta_key_token("title")
		meta_value_token("Hello")

		config_close_token()
	]

	assert tokens == accept
}

fn test_html_with_as_block() {
	mut lexer := lexer_new('html as body do
<body>
  @html[navbar]
  @view
  @html[footer]
</body>
end')

	tokens := lexer.tokenize()

	accept := [
		html_open_token('body')
		text_token('<body>')
		text_token("\n")
		text_token('  ')
		variable_token('navbar', true)
		text_token("\n")
		text_token('  ')
		variable_token('view', false)
		text_token("\n")
		text_token('  ')
		variable_token('footer', true)
		text_token("\n")
		text_token('</body>')
		text_token("\n")
		html_close_token()
	]

	assert tokens == accept
}

fn test_html_block() {
	mut lexer := lexer_new('html do
<p>Articles:</p>
@posts
end')

	tokens := lexer.tokenize()

	accept := [
		html_open_token('default')
		text_token('<p>Articles:</p>')
		text_token("\n")
		variable_token('posts', false)
		text_token("\n")
		html_close_token()
	]

	assert tokens == accept
}

fn test_lexer_heading_with_emphasis() {
	mut lexer := lexer_new("### Hello *world*")
	tokens 		:= lexer.tokenize()
	accept 		:= [
		heading_token(3)
		text_token("Hello ")
		emphasis_token(true)
		text_token("world")
		emphasis_token(false)
		paragraph_break_token()
	]

	assert tokens == accept
}

fn test_lexer_blockquote() {
	mut lexer := lexer_new("> Ahoj")
	tokens 		:= lexer.tokenize()
	accept 		:= [
		blockquote_token()
		text_token("Ahoj")
		paragraph_break_token()
	]

	assert tokens == accept
}

fn test_lexer_blockcode() {
	mut lexer := lexer_new("``` ruby\nputs \"hello\"\n```")
	tokens 		:= lexer.tokenize()
	accept 		:= [
		code_block_open_token('ruby')
		text_token("puts \"hello\"")
		code_block_close_token()
	]

	assert tokens == accept
}

fn test_lexer_codeblock_ignores_markdown() {
	mut lexer := lexer_new("```v\n*not italic*\n```")
	tokens 		:= lexer.tokenize()
	accept 		:= [
		code_block_open_token("v")
		text_token("*not italic*")
		code_block_close_token()
	]

	assert tokens == accept
}

fn test_inline() {
	mut lexer := lexer_new("This is *emphasis*, **strong**, `code`, [link](url), ![img](url) and \\escaped")
	tokens 		:= lexer.tokenize()
	accept 		:= [
		text_token("This is ")
		emphasis_token(true)
		text_token("emphasis")
		emphasis_token(false)
		text_token(", ")
		strong_token(true)
		text_token("strong")
		strong_token(false)
		text_token(", ")
		code_span_token(true)
		text_token("code")
		code_span_token(false)
		text_token(", ")
		link_start_token()
		text_token("link")
		link_end_token()
		url_start_token()
		text_token("url")
		url_end_token()
		text_token(", ")
		image_token()
		link_start_token()
		text_token("img")
		link_end_token()
		url_start_token()
		text_token("url")
		url_end_token()
		text_token(" and ")
		escape_token()
		text_token("escaped")
	]

	assert tokens == accept
}

fn test_unordered_list() {
	mut lexer := lexer_new("- item one\n- item two")
	tokens := lexer.tokenize()

	accept := [
		list_item_token(0)
		text_token("item one")
		list_item_token(0)
		text_token("item two")
	]

	assert tokens == accept
}

fn test_ordered_list() {
	mut lexer := lexer_new("1. first\n2. second")
	tokens := lexer.tokenize()

	accept := [
		list_item_number_token(1, 0)
		text_token("first")
		list_item_number_token(2, 0)
		text_token("second")
	]

	assert tokens == accept
}

fn test_nested_list() {
	mut lexer := lexer_new("- a\n  - b\n    - c")
	tokens := lexer.tokenize()

	accept := [
		list_item_token(0)
		text_token("a")
		list_item_token(1)
		text_token("b")
		list_item_token(2)
		text_token("c")
	]

	assert tokens == accept
}

fn test_mixed_list() {
	mut lexer := lexer_new("1. a\n   - b\n   - c\n2. d")
	tokens := lexer.tokenize()

	accept := [
		list_item_number_token(1, 0)
		text_token("a")

		list_item_token(1)
		text_token("b")

		list_item_token(1)
		text_token("c")

		list_item_number_token(2, 0)
		text_token("d")
	]

	assert tokens == accept
}

fn test_list_with_spaces() {
	mut lexer := lexer_new("   - spaced")
	tokens := lexer.tokenize()

	accept := [
		list_item_token(1)
		text_token("spaced")
	]

	assert tokens == accept
}

fn test_lexer_code_span() {
	mut lexer := lexer_new("`ahoj světe`")
	tokens := lexer.tokenize()

	accept := [
		code_span_token(true)
		text_token("ahoj světe")
		code_span_token(false)
	]

	assert tokens == accept
}
