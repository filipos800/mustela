module dsl

import src.core

fn test_parser_meta() {
	mut lexer := lexer_new('meta do
	name: 		 "Filip"
	last_name: "Vrba"
end')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.MetaNode{
        data: {'name': 'Filip', 'last_name': 'Vrba'}
    	}
		]
	}

	assert ast == accept
}

fn test_parser_config() {
	mut lexer := lexer_new('config do
	name: 		 "Filip"
	last_name: "Vrba"
end')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.ConfigNode{
        data: {'name': 'Filip', 'last_name': 'Vrba'}
    	}
		]
	}

	assert ast == accept
}

fn test_parser_html_block() {
	mut lexer := lexer_new('html do
<p>Articles:</p>
@posts
end')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.HtmlBlockNode{
        name: 'default'
        children: [
					core.TextNode{
            text: '<p>Articles:</p>'
						is_raw: true
       		},
					core.TextNode{
						text: "\n"
						is_raw: true
					},
					core.VariableNode{
            name: 'posts'
            is_html: false
        	}
					core.TextNode{
						text: "\n"
						is_raw: true
					},
				]
    	}
		]
	}

	assert ast == accept
}

fn test_parser_variable() {
	// Proměnná nesmí být v Markdownu aktivní.
	mut lexer := lexer_new('# Article: @title\nahoj jak to jde')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.HeadingNode{
        level: 1
        children: [ core.TextNode{
					text: 'Article: @title'
					is_raw: false
				}]
    	},
			core.ParagraphNode{
        children: [ core.TextNode{
					text: 'ahoj jak to jde'
					is_raw: false
				}]
    	}
		]
	}

	assert ast == accept
}

fn test_parser_html_block_with_as() {
	mut lexer := lexer_new('html as body do
<body>
  @html[navbar]
  @view
  @html[footer]
</body>
end')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.HtmlBlockNode{
        name: 'body'
        children: [
					core.TextNode{
						text: '<body>'
						is_raw: true
					},
					core.TextNode{
						text: "\n"
						is_raw: true
					},
					core.TextNode{
						text: '  '
						is_raw: true
					},
					core.VariableNode{
						name: 'navbar'
						is_html: true
					},
					core.TextNode{
						text: "\n"
						is_raw: true
					},
					core.TextNode{
						text: '  '
						is_raw: true
					},
					core.VariableNode{
						name: 'view'
						is_html: false
					},
					core.TextNode{
						text: "\n"
						is_raw: true
					},
					core.TextNode{
						text: '  '
						is_raw: true
					},
					core.VariableNode{
						name: 'footer'
						is_html: true
					},
					core.TextNode{
						text: "\n"
						is_raw: true
					},
					core.TextNode{
						text: '</body>'
						is_raw: true
					}
					core.TextNode{
						text: "\n"
						is_raw: true
					}
				]
			}
		]
	}

	assert ast == accept
}

fn test_parser_heading_with_inline() {
	mut lexer := lexer_new('## Ahoj *tučné uvnitř **kurzívy***')
	tokens := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast := parser.parse()

	accept := core.Document{
    children: [
			core.HeadingNode {
        level: 2
        children: [
					core.TextNode { text: 'Ahoj ', is_raw: false },
					core.EmphasisNode {
						children: [
							core.TextNode { text: 'tučné uvnitř ', is_raw: false },
							core.StrongNode { children: [ core.TextNode{ text: 'kurzívy', is_raw: false } ] }
						]
					}
				]
    	}
		]
	}

	assert ast == accept
}

fn test_parser_blockcode() {
	mut lexer  := lexer_new("``` ruby\nputs \"hello\"\n```")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept 		 := core.Document{
    children: [
			core.CodeBlockNode{
        lang:    'ruby'
        content: 'puts "hello"'
    	}
		]
	}

	assert ast == accept
}

fn test_parser_blockquote() {
	mut lexer  := lexer_new("> *tučné uvnitř **kurzívy***")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept 		 := core.Document{
    children: [
			core.BlockquoteNode{
        children: [
					core.ParagraphNode{
            children: [
							core.EmphasisNode{
                children: [
									core.TextNode{ text: 'tučné uvnitř ', is_raw: false },
									core.StrongNode{
                    children: [ core.TextNode{ text: 'kurzívy', is_raw: false } ]
                	}
								]
            	}
						]
        	}
				]
    	}
		]
	}

	assert ast == accept
}

fn test_parser_list() {
	mut lexer  := lexer_new("- Rodič
  - Dítě 1
  - Dítě 2
- Další rodič")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept 		 := core.Document{
    children: [
			core.ListNode{
				items: [
					core.ListItemNode{
						level: 0
						children: [ core.TextNode{ text: 'Rodič', is_raw: false }]
						number: 0
					},
					core.ListItemNode{
						level: 1
						children: [ core.TextNode{ text: 'Dítě 1', is_raw: false }]
						number: 0
					},
					core.ListItemNode{
						level: 1
						children: [ core.TextNode{ text: 'Dítě 2', is_raw: false }]
						number: 0
					},
					core.ListItemNode{
						level: 0
						children: [ core.TextNode{ text: 'Další rodič', is_raw: false }]
						number: 0
					}
				]
			}
		]
	}

	assert ast == accept
}

fn test_parser_list_numbers() {
	mut lexer  := lexer_new("1. První
2. Druhá")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept		 := core.Document{
    children: [
			core.ListNode{
        items: [
					core.ListItemNode{
            level: 0
            children: [ core.TextNode{ text: 'První', is_raw: false }]
            number: 1
        	},
					core.ListItemNode{
            level: 0
            children: [ core.TextNode{ text: 'Druhá', is_raw: false }]
            number: 2
        	}
				]
    	}
		]
	}
	assert ast == accept
}

fn test_parser_list_with_heading() {
	mut lexer  := lexer_new("- Bod jedna
- Bod dva

## Nadpis po seznamu")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept		 := core.Document{
    children: [
			core.ListNode{
        items: [
					core.ListItemNode{
            level: 0
            children: [ core.TextNode{ text: 'Bod jedna', is_raw: false }]
            number: 0
        	}, core.ListItemNode{
            level: 0
            children: [ core.TextNode{ text: 'Bod dva', is_raw: false }]
            number: 0
        	}
				]
    	},
			core.HeadingNode{
        level: 2
        children: [ core.TextNode{ text: 'Nadpis po seznamu', is_raw: false }]
    	}
		]
	}
	assert ast == accept
}

fn test_parser_code_span() {
	mut lexer  := lexer_new("`text s *kurzívou*`")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept		 := core.Document{
    children: [
			core.ParagraphNode{
        children: [ core.CodeSpanNode{ text: 'text s kurzívou' }]
    	}
		]
	}
	assert ast == accept
}

fn test_parser_link() {
	mut lexer  := lexer_new("[Google](https://google.com/)")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept := core.Document{
    children: [
			core.ParagraphNode{
        children: [
					core.LinkNode{
            text: [ core.TextNode{ text: 'Google', is_raw: false }]
            url: 'https://google.com/'
        	}
				]
    	}
		]
	}

	assert ast == accept
}

fn test_parser_image() {
	mut lexer  := lexer_new("![FV Avatar](https://avatars.githubusercontent.com/u/223070029)")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept := core.Document{
    children: [
			core.ImageBlockNode{
        image: core.ImageNode{
					alt: [ core.TextNode{ text: 'FV Avatar', is_raw: false }]
					url: 'https://avatars.githubusercontent.com/u/223070029'
				}
    	}
		]
	}
	assert ast == accept
}

fn test_parser_input_hell() {
	mut lexer  := lexer_new("Toto je **tučný text s [odkazem, co má v sobě `kód` a *kurzívu*](url)**.")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept		 := core.Document{
    children: [
			core.ParagraphNode{
        children: [
					core.TextNode{ text: 'Toto je ', is_raw: false },
					core.StrongNode{
            children: [
							core.TextNode{ text: 'tučný text s ', is_raw: false },
							core.LinkNode{
                text: [
									core.TextNode{ text: 'odkazem, co má v sobě ', is_raw: false },
									core.CodeSpanNode{ text: 'kód' },
									core.TextNode{ text: ' a ', is_raw: false },
									core.EmphasisNode{
										children: [ core.TextNode{ text: 'kurzívu', is_raw: false }]
									}
								]
                url: 'url'
            	}
						]
					},
					core.TextNode{ text: '.', is_raw: false }
				]
    	}
		]
	}
	assert ast == accept
}

fn test_parser_escape() {
	mut lexer  := lexer_new("Odkaz na \\[Vlang\\]: [**Tučný `kód`**](https://vlang.io) a rozbitá \\*kurzíva\\*.")
	tokens 		 := lexer.tokenize()
	mut parser := parser_new(tokens)
	ast 			 := parser.parse()

	accept		 := core.Document{
    children: [
			core.ParagraphNode{
        children: [
					core.TextNode{ text: 'Odkaz na ', is_raw: false },
					core.TextNode{ text: '[', is_raw: false },
					core.TextNode{ text: 'Vlang', is_raw: false },
					core.TextNode{ text: ']', is_raw: false },
					core.TextNode{ text: ': ', is_raw: false },
					core.LinkNode{
            text: [
							core.StrongNode{
                children: [
									core.TextNode{ text: 'Tučný ', is_raw: false },
									core.CodeSpanNode{ text: 'kód' }
								]
            	}
						]
            url: 'https://vlang.io'
					},
					core.TextNode{ text: ' a rozbitá ', is_raw: false },
					core.TextNode{ text: '*', is_raw: false }, 
					core.TextNode{ text: 'kurzíva', is_raw: false },
					core.TextNode{ text: '*', is_raw: false },
					core.TextNode{ text: '.', is_raw: false }
				]
    	}
		]
	}
	assert ast == accept
}
