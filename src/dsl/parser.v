module dsl

import src.core

@[heap]
struct Parser {
mut:
	tokens []Token
	pos int
}

fn parser_new(tokens []Token) &Parser {
	return &Parser{
		tokens: tokens
		pos: 		0
	}
}

fn (mut self Parser) reset(tokens []Token) {
	self.tokens = tokens
	self.pos 		= 0
}

// --- POMOCNÉ METODY ---

fn (mut self Parser) peek() Token {
	if self.pos >= self.tokens.len {
		return eof_token()
	}
	return self.tokens[self.pos]
}

fn (mut self Parser) eat() Token {
	token := self.tokens[self.pos]
	self.pos++
	return token
}

// --- HLAVNÍ PARSOVACÍ LOGIKA ---

fn (mut self Parser) parse() core.Document {
	mut document := core.Document{}

	for self.pos < self.tokens.len {
		if node := self.parse_block() {
			document.children << node
		}
	}
	return document
}

fn (mut self Parser) parse_block() ?core.BlockNode {
	token := self.peek()

	if token.type is BlockTokenType {
		match token.type {
			.meta_block_open {
				return self.parse_meta()
			}
			.config_block_open {
				return self.parse_config()
			}
			.html_block_open {
    		return self.parse_html_block()
			}
			.heading {
				return self.parse_heading()
			}
			.code_block_open {
				return self.parse_code_block()
			}
			.blockquote_marker {
				return self.parse_blockquote()
			}
			.list_item_marker, .list_item_number {
				return self.parse_list()
			}
			.horizontal_rule {
				self.eat()
				return core.HorizontalRuleNode{}
			}
			.paragraph_break {
				self.eat()
				return none
			}
			else {
				// Pokud to není známý blok, zkusíme odstavec (Inline text)
				return self.parse_paragraph()
			}
		}
	}

	return self.parse_paragraph()
}

// --- PARSOVÁNÍ KONKRÉTNÍCH BLOKŮ ---

fn (mut self Parser) parse_code_block() core.CodeBlockNode {
	open_token := self.eat() // Sežere ```lang
	lang 			 := get_token_value_string(open_token.value)
	mut content := ""

	for self.pos < self.tokens.len {
		token := self.peek()

		if token.type is BlockTokenType {
			if token.type == .code_block_close || token.type == .eof {
				self.eat()
				break
			}
		}

		t 	:= self.eat()
		val := get_token_value_string(t.value)
		content += val + "\n"
	}

	return core.CodeBlockNode{
		lang:  	 lang
		content: content.trim_space()
	}
}

fn (mut self Parser) parse_paragraph() core.BlockNode {
	elements := self.parse_inline_elements()

	if elements.len == 1 {
    first := elements[0]
    if first is core.ImageNode {
      return core.ImageBlockNode{
        image: first
      }
    }
  }

	return core.ParagraphNode{
		children: elements
	}
}

fn (mut self Parser) parse_meta() core.MetaNode {
	self.eat() // sežrat meta_block_open
  mut data := map[string]string{}

  // Běžíme, dokud nenarazíme na konec nebo EOF
  for {
    token := self.peek()
		match token.type {
			BlockTokenType {
				if token.type == .meta_block_close || token.type == .eof {
					break
				}

				if token.type == .meta_key {
					key_token := self.eat()
					// Očekáváme, že lexer dal hodnotu hned za klíč
					val_token := self.eat() 

					key := get_token_value_string(key_token.value)
					val := get_token_value_string(val_token.value)
					data[key] = val
				} else {
					self.eat()
				}
			}
			else {
				self.eat() // přeskočit cokoli jiného (např. nečekaný text)
			}
		}
  }

  self.eat() // definitivně sežrat meta_block_close
  return core.MetaNode{ data: data }
}

fn (mut self Parser) parse_config() core.ConfigNode {
	self.eat() // sežrat config_block_open
  mut data := map[string]string{}

  // Běžíme, dokud nenarazíme na konec nebo EOF
  for {
    token := self.peek()
		match token.type {
			BlockTokenType {
				if token.type == .config_block_close || token.type == .eof {
					break
				}

				if token.type == .meta_key {
					key_token := self.eat()
					// Očekáváme, že lexer dal hodnotu hned za klíč
					val_token := self.eat() 

					key := get_token_value_string(key_token.value)
					val := get_token_value_string(val_token.value)
					data[key] = val
				} else {
					self.eat()
				}
			}
			else {
				self.eat() // přeskočit cokoli jiného (např. nečekaný text)
			}
		}
  }

  self.eat() // definitivně sežrat config_block_close
  return core.ConfigNode{ data: data }
}

fn (mut self Parser) parse_html_block() core.HtmlBlockNode {
	open_token := self.eat()
	name := get_token_value_string(open_token.value)
	mut children := []core.InlineNode{}

	for self.pos < self.tokens.len {
		token := self.peek()

		if token.type is BlockTokenType {
			if token.type == .html_block_close || token.type == .eof {
				self.eat()  // sežere html_block_close
				break
			}
		}

		match token.type {
			InlineTokenType {
				match token.type {
					.text {
						t := self.eat()
						children << core.TextNode{
							text: get_token_value_string(t.value)
							is_raw: true
						}
					}
					.variable {
						t 	:= self.eat()
						val := get_token_value_variable(t.value)
						children << core.VariableNode{
							name: val.name
							is_html: val.is_html
						}
					}
					else {
						self.eat()
					}
				}
			} else {
				self.eat()
				children << core.TextNode{ text: "\n", is_raw: false }
			}
		}
	}

	return core.HtmlBlockNode{
		name: 		name
		children: children
	}
}

fn (mut self Parser) parse_heading() core.HeadingNode {
	token 	 := self.eat()
	level 	 := get_token_value_int(token.value)
	children := self.parse_inline_elements()

	if self.peek().type is BlockTokenType {
		if self.peek().type == .paragraph_break {
			self.eat()
		}
	}

	return core.HeadingNode{
		level: level, children: children
	}
}

fn (mut self Parser) parse_blockquote() core.BlockquoteNode {
  mut children := []core.BlockNode{}

  for self.pos < self.tokens.len {
    token := self.peek()

    if token.type is BlockTokenType {
      match token.type {
        .blockquote_marker {
          self.eat() // Sežrat '>'
          if node := self.parse_block() {
            children << node
          }
          // Po parsování bloku (řádku) pokračujeme v cyklu a koukáme na další token
          continue 
        }
        .paragraph_break {
          // Tady je ta změna:
          // Podíváme se, co je ZA tímto breakem. 
          // Pokud tam není další '>', tak citace definitivně končí.
          self.eat() // Sežrat break
          next_token := self.peek()
          
          if next_token.type is BlockTokenType {
            if next_token.type == .blockquote_marker {
              // Následuje další řádek citace, pokračujeme v cyklu
              continue
            }
          }
          
          // Pokud po breaku není další '>', citace končí
          break
        }
        else {
          // Jakýkoli jiný BlockToken (třeba nadpis bez '>') ukončí citaci
          break
        }
      }
    } else {
      // Inline tokeny (text bez '>') by sem teoreticky neměly dopadnout, 
      // ale pro jistotu ukončíme blok.
      break
    }
  }

  return core.BlockquoteNode{
    children: children
  }
}

fn (mut self Parser) parse_list() core.ListNode {
  mut items := []core.ListItemNode{}
  
  // Podíváme se na první token, abychom určili "režim" tohoto seznamu
  first_token := self.peek()
  is_ordered_mode := first_token.type is BlockTokenType && first_token.type == .list_item_number

  for self.pos < self.tokens.len {
    token := self.peek()

    if token.type is BlockTokenType {
      match token.type {
        .list_item_marker {
          // Pokud jsme v režimu čísel (1.), ale přišla odrážka (-), 
          // ukončíme tento ListNode a necháme parser vytvořit nový.
          if is_ordered_mode { break }
          
          t := self.eat()
          level := get_token_value_int(t.value)
          items << core.ListItemNode{
            level: level
            number: 0
            children: self.parse_inline_elements()
          }
        }
        .list_item_number {
          // Pokud jsme v režimu odrážek (-), ale přišlo číslo (1.), končíme.
          if !is_ordered_mode { break }
          
          t := self.eat()
          item_val := get_token_value_item_number(t.value)
          items << core.ListItemNode{
            level: item_val.level
            number: item_val.number
            children: self.parse_inline_elements()
          }
        }
        else {
          // Jakýkoli jiný blok (nadpis, text, break) seznam ukončí
          break
        }
      }
    } else {
      break
    }
  }

  return core.ListNode{
    items: items
  }
}

// --- INLINE PARSER (REKURZIVNÍ) ---

fn (mut self Parser) parse_inline_elements() []core.InlineNode {
	return self.parse_inline_until_toggle(.none_stop)
}

fn (mut self Parser) parse_inline_until_toggle(target_type InlineTokenType) []core.InlineNode {
	mut nodes := []core.InlineNode{}

	for self.pos < self.tokens.len {
    token := self.peek()

		if token.type is BlockTokenType {
      return nodes
    }

		if token.type is InlineTokenType {
      if token.type == target_type {
        self.eat() // Sežereme ten zavírací marker
        return nodes
      }
    }

		match token.type {
      InlineTokenType {
        match token.type {
          .text {
            t := self.eat()
            nodes << core.TextNode{
							text: get_token_value_string(t.value)
							is_raw: false
						}
          }
					.url_start {
						self.eat()
						nodes << core.TextNode{ text: '(', is_raw: false }
					}
					.url_end {
						self.eat()
						nodes << core.TextNode{ text: ')', is_raw: false }
					}
					.link_end {
						self.eat()
						nodes << core.TextNode{ text: ']', is_raw: false }
					}
					.emphasis_marker {
						is_open := get_token_value_bool(self.eat().value)
						if is_open {
							nodes << core.EmphasisNode{
								children: self.parse_inline_until_toggle(.emphasis_marker)
							}
						}
					}
					.strong_marker {
						is_open := get_token_value_bool(self.eat().value)
						if is_open {
							nodes << core.StrongNode{
								children: self.parse_inline_until_toggle(.strong_marker)
							}
						}
					}
					.code_span {
						nodes << self.parse_code_span_internal()
					}
					.image_marker {
						self.eat() // sežrat '!'

						if self.peek().type is InlineTokenType {
							if self.peek().type == .link_start {
								nodes << self.parse_link_or_image(true)
							} else {
								nodes << core.TextNode{ text: '!', is_raw: false }
							}
						} else {
							nodes << core.TextNode{ text: '!', is_raw: false }
						}
					}
					.link_start {
						nodes << self.parse_link_or_image(false)
					}
					.escape {
						self.eat()
						if self.pos < self.tokens.len {
							t := self.eat()
							escape_char := get_escaped_char(t)

							if escape_char != '' {
								nodes << core.TextNode{ text: escape_char, is_raw: false }
							}
						}
					}
          else {
            self.eat()
          }
        }
      }
      else {
        self.eat()
      }
    }
  }

	return nodes
}

fn (mut self Parser) parse_link_or_image(is_image bool) core.InlineNode {
		start_pos := self.pos
		prefix := if is_image { "!" } else { "" }
    self.eat() // Sežrat '['
    display_nodes := self.parse_inline_until_toggle(.link_end)

    token := self.peek()
    if token.type is InlineTokenType {
			if token.type == .url_start {
				self.eat() // Sežrat '('

				url_token := self.eat()
				url := get_token_value_string(url_token.value)

				if self.peek().type is InlineTokenType && self.peek().type == .url_end {
					self.eat() // Sežrat ')'
				}

				if is_image {
					return core.ImageNode {
						alt: display_nodes
						url: url
					}
				} else {
					return core.LinkNode{
						text: display_nodes
						url:  url
					}
				}
			}
    }

		self.pos = start_pos + 1
		recovery_text := prefix + "["
		return core.TextNode{ text: recovery_text, is_raw: false }
    // return core.TextNode{ text: "[neplatný odkaz]", is_raw: false }
}

fn (mut self Parser) parse_code_span_internal() core.InlineNode {
	is_open := get_token_value_bool(self.eat().value)
	if !is_open {
		return core.TextNode{ text: '`', is_raw: false }  // fallback
	}

	mut content := ""
	for self.pos < self.tokens.len {
		t := self.peek()
		if t.type is InlineTokenType {
			if t.type == .code_span {
				self.eat()  // zavření
				break
			}
		}

		content += get_token_value_string(self.eat().value)
	}

	return core.CodeSpanNode{ text: content }
}
