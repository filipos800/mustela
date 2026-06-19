module dsl

@[heap]
struct Lexer {
mut:
	input  string
	tokens []Token

	in_code_block 	bool
	in_meta_block 	bool
	in_config_block bool
	in_emphasis			bool
	in_srong				bool
	in_code_span		bool
	in_html_block		bool
}

fn lexer_new(input string) &Lexer {
	return &Lexer {
		input:  			 input,
		tokens: 			 []Token{}
	}
}

fn (mut self Lexer) reset(input string) {
	self.input	 = input
	self.tokens = []Token{}

	self.in_code_block 	 = false
	self.in_meta_block 	 = false
	self.in_config_block = false
	self.in_emphasis	 	 = false
	self.in_srong			 	 = false
	self.in_code_span	 	 = false
	self.in_html_block	 = false
}

fn (mut self Lexer) tokenize() []Token {
	lines := self.input.split_into_lines()
	for line in lines {
		self.lex_line(line)

		if line.trim_space().len == 0 {
			if !self.in_code_block && !self.in_meta_block && !self.in_config_block && !self.in_html_block {
				self.tokens << paragraph_break_token()
			}
		}
	}

	return self.tokens
}

fn (mut self Lexer) lex_line(line string) {
	// Block code
	if line.starts_with('```') || line.starts_with('~~~') {
		self.lex_block_code(line)
		return
	}

	if self.in_code_block {
		self.tokens << text_token(line)
		return
	}

	// Meta
	// Meta - block start
	if line.trim_space() == "meta do" {
		self.tokens << meta_open_token()
		self.in_meta_block = true
		return
	}

	// Meta - block end
	if line.trim_space() == "end" && self.in_meta_block {
		self.tokens << meta_close_token()
		self.in_meta_block = false
		return
	}

	// Meta - content
	if self.in_meta_block {
		self.lex_meta_line(line)
		return
	}

	// Config
	// Config - block start
	if line.trim_space() == "config do" {
		self.tokens << config_open_token()
		self.in_config_block = true
		return
	}

	// Config - block end
	if line.trim_space() == "end" && self.in_config_block {
		self.tokens << config_close_token()
		self.in_config_block = false
		return
	}

	// Config - content
	if self.in_config_block {
		self.lex_config_line(line)
		return
	}

	trimmed := line.trim_space()

	if trimmed.len == 0 {
		return
	}

	// HTML block
	if trimmed.starts_with('html') && trimmed.ends_with('do') {
		parts := trimmed.split(' ')
		mut block_name := ''

		if parts.len >= 4 && parts[1] == 'as' {
			block_name = parts[2]
		} else if parts.len == 2 {
			block_name = 'default'
		}

		self.tokens << html_open_token(block_name)
		self.in_html_block = true
		return
	}

	if self.in_html_block {
		if trimmed == 'end' {
			self.tokens << html_close_token()
			self.in_html_block = false
		} else {
			self.lex_html_content(line)
		}

		return
	}

	// Heading
	if line.starts_with('#') {
		self.lex_heading(line)
		return
	}

	// Blockquote
	if line.starts_with('>') {
		self.tokens << blockquote_token()
    
    mut content := line[1..]
    if content.len > 0 && content[0] == ` ` {
        content = content[1..]
    }
    
		if content.starts_with('#') {
      self.lex_heading(content)
    } else {
			self.lex_inline(content)
			self.tokens << paragraph_break_token()
		}
		return
	}

	// List (unordered + ordered + indent)
	mut indent := 0
	for indent < line.len && line[indent] == ` ` {
		indent++
	}

	trimmed_line := line[indent..]

	// Unordered list (-, *, +)
	if trimmed_line.starts_with('- ') || trimmed_line.starts_with('* ') || trimmed_line.starts_with('+ ') {
		self.tokens << list_item_token(indent / 2)
		self.lex_inline(trimmed_line[2..])
		return
	}

	// Ordered list (1. 2. ...)
	mut i := 0
	for i < trimmed_line.len && trimmed_line[i].is_digit() {
		i++
	}

	if i > 0 && i < trimmed_line.len && trimmed_line[i] == `.` && i + 1 < trimmed_line.len && trimmed_line[i+1] == ` ` {
		num := trimmed_line[..i].int()
		self.tokens << list_item_number_token(num, indent / 2)
		self.lex_inline(trimmed_line[(i + 2)..])
		return
	}

	// Horizontal rule
	if trimmed.starts_with('---') || trimmed.starts_with('***') {
		self.tokens << horizontal_rule_token()
		return
	}

	// default = paragraph text
	self.lex_inline(line)
}

// HTML

fn (mut self Lexer) lex_html_content(line string) {
	mut pos := 0
	for pos < line.len {
		if line[pos] == `@` {
			pos++  // přeskoč @

			if pos + 4 < line.len && line[pos..(pos + 5)] == 'html[' {
				pos += 5  // přeskoč html[
				inner_start := pos

				for pos < line.len && line[pos] != `]` {
					pos++
				}

				name := line[inner_start..pos]
				pos++  // přeskoč ]

				self.tokens << variable_token(name, true)
			} else {
				inner_start := pos

				for pos < line.len && (line[pos].is_alnum() ||
					line[pos] == `_`)
				{
					pos++
				}

				name := line[inner_start..pos]

				self.tokens << variable_token(name, false)
			}
		} else {
			start := pos
			for pos < line.len && line[pos] != `@` {
				pos++
			}
			self.tokens << text_token( line[start..pos] )
		}
	}

	self.tokens << text_token("\n")
}

// Meta

fn (mut self Lexer) lex_meta_line(line string) {
	trimmed := line.trim_space()
	if trimmed.len == 0 {
		return
	}

	colon_index := trimmed.index(':') or { return }

	key   		:= trimmed[..colon_index].trim_space()
	mut value := trimmed[(colon_index + 1)..].trim_space()

	// Odstranění uvozovek
	if value.len >= 2 && value[0] == `"` &&
		 value[value.len - 1] == `"`
	{
		value = value[1 .. (value.len - 1)]
	}

	self.tokens << meta_key_token(key)
	self.tokens << meta_value_token(value)
}

// Config

fn (mut self Lexer) lex_config_line(line string) {
	self.lex_meta_line(line)
}

// Markdown

fn (mut self Lexer) lex_heading(line string) {
	mut level := 0

	for level < line.len && line[level] == `#` {
		level++
	}

	if level > 6 {
		level = 6
	}

	is_whitespace := level < line.len && line[level] == ` `
	if is_whitespace {
		self.tokens << heading_token(level)
		self.lex_inline(line[(level + 1) ..])
		self.tokens << paragraph_break_token()
	} else {
		self.lex_inline(line)
		self.tokens << paragraph_break_token()
	}
}

fn (mut self Lexer) lex_block_code(line string) {
	if !self.in_code_block {
		lang := line[3..].trim_space()

		self.tokens << code_block_open_token(lang)
		self.in_code_block = true
	} else {
		self.tokens << code_block_close_token()
		self.in_code_block = false
	}
}

fn (mut self Lexer) lex_inline(text string) {
	mut pos := 0

	for pos < text.len {
		match text[pos] {
			`*` {
				is_strong := pos + 1 < text.len && text[pos + 1] == `*`
				if is_strong {
					self.in_srong = !self.in_srong
					self.tokens << strong_token(self.in_srong)
					pos += 2
				} else {
					self.in_emphasis = !self.in_emphasis
					self.tokens << emphasis_token(self.in_emphasis)
					pos++
				}
			}
			`\`` {
				self.in_code_span = !self.in_code_span
				self.tokens << code_span_token(self.in_code_span)
				pos++
			}
			`[` {
				if self.in_code_span {
        		self.tokens << text_token("[")
					} else {
						self.tokens << link_start_token()
					}
				pos++
			}
			`]` {
				if self.in_code_span {
					self.tokens << text_token("]")
				} else {
					self.tokens << link_end_token()
				}
				pos++
			}
			`(` {
				if self.in_code_span {
					self.tokens << text_token("(")
				} else {
					self.tokens << url_start_token()
				}
				pos++
			}
			`)` {
				if self.in_code_span {
					self.tokens << text_token(")")
				} else {
					self.tokens << url_end_token()
				}
				pos++
			}
			`!` {
				if self.in_code_span {
					self.tokens << text_token("!")
				} else {
					self.tokens << image_token()
				}
				pos++
			}
			`\\` {
				if pos + 1 >= text.len {
          self.tokens << text_token("\\")
          pos++
        } else {
          escaped_char := text[pos + 1].ascii_str()
          self.tokens << text_token(escaped_char)
          pos += 2
        }
			}
			else {
				start := pos

				for pos < text.len && !(text[pos] in [`*`, `\``, `!`, `\\`, `[`, `]`, `(`, `)`]) {
					pos++
				}

				self.tokens << text_token(text[start .. pos])
			}
		}
	}
}
