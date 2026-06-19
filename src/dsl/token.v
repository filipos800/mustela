module dsl

enum BlockTokenType {
	eof

	meta_block_open		  // meta do
	meta_key						// lang:
	meta_value					// "cs"
	meta_block_close  	// end

	config_block_open		// config do
	config_block_close	// end

	html_block_open     // html [as name] do
	html_block_close    // end

	heading  					  // HEADING(level)
	paragraph_break
	blockquote_marker   // (>)
	list_item_marker    // (-, *, +)
	list_item_number		// (1. )
	code_block_open			// (``` nebo ~~~)
	code_block_close    // (``` nebo ~~~)
	horizontal_rule  		// (---, ***)
}

enum InlineTokenType {
	none_stop
	text
	variable
	emphasis_marker   // (* nebo _)
	strong_marker  	  // (** nebo __)
	code_span  			  // (`code`)
	link_start  			// ([)
	link_end  				// (])
	url_start  			  // (()
	url_end  				  // ())
	image_marker  		// (!)
	escape  					// (\)
}

type TokenType  = BlockTokenType | InlineTokenType
interface ITokenValue {}

struct StringTokenValue {
	text string
}

struct IntTokenValue {
	number int
}

struct BoolTokenValue {
	is bool
}

struct ItemNumberTokenValue {
	number int
	level  int
}

struct VariableTokenValue {
	name    string
	is_html bool
}

struct Token {
	type  TokenType
	value ?ITokenValue
}

fn token_new(type TokenType, value ?ITokenValue) Token {
	return Token{
		type: type,
		value: value
	}
}

// getters

fn get_token_value_string(value ?ITokenValue) string {
	if v := value {
		if v is StringTokenValue {
			return v.text
		}
	}
	return ""
}

fn get_token_value_int(value ?ITokenValue) int {
	if v := value {
		if v is IntTokenValue {
			return v.number
		}
	}
	return 0
}

fn get_token_value_bool(value ?ITokenValue) bool {
	if v := value {
		if v is BoolTokenValue {
			return v.is
		}
	}
	return false
}

fn get_token_value_item_number(value ?ITokenValue) ItemNumberTokenValue {
	if v := value {
		if v is ItemNumberTokenValue {
			return *v  // deference
		}
	}

	return ItemNumberTokenValue{
		number: 0,
		level: 0
	}
}

fn get_token_value_variable(value ?ITokenValue) VariableTokenValue {
	if v := value {
		if v is VariableTokenValue {
			return *v
		}
	}

	return VariableTokenValue{
		name: 	 ''
		is_html: false
	}
}

fn get_escaped_char(token Token) string {
	match token.type {
		InlineTokenType {
			match token.type {
				.emphasis_marker { return '*' }
				.strong_marker   { return '**' }
				.code_span       { return '`' }
				.link_start      { return '[' }
				.link_end        { return ']' }
				.url_start       { return '(' }
				.url_end         { return ')' }
				.image_marker    { return '!' }
				.escape          { return "\\" }
				.text            {
					return get_token_value_string(token.value)
				}
				else             { return '' }
			}
		}
		else {
			return ''
		}
	}

	return ''
}

// Pomocné funkce pro BlockTokenType

fn eof_token() Token {
	return token_new(BlockTokenType.eof, none)
}

// Meta

fn meta_open_token() Token {
	return token_new(BlockTokenType.meta_block_open, none)
}

fn meta_close_token() Token {
	return token_new(BlockTokenType.meta_block_close, none)
}

fn meta_key_token(key string) Token {
	return token_new(BlockTokenType.meta_key, StringTokenValue{
		text: key
	})
}

fn meta_value_token(value string) Token {
	return token_new(BlockTokenType.meta_value, StringTokenValue{
		text: value
	})
}

// Config

fn config_open_token() Token {
	return token_new(BlockTokenType.config_block_open, none)
}

fn config_close_token() Token {
	return token_new(BlockTokenType.config_block_close, none)
}

// HTML

fn html_open_token(value string) Token {
	return token_new(BlockTokenType.html_block_open, StringTokenValue{
		text: value
	})
}

fn html_close_token() Token {
	return token_new(BlockTokenType.html_block_close, none)
}

// Markdown

fn heading_token(level int) Token {
	return token_new(BlockTokenType.heading, IntTokenValue{
		number: level
	})
}

fn paragraph_break_token() Token {
	return token_new(BlockTokenType.paragraph_break, none)
}

fn blockquote_token() Token {
	return token_new(BlockTokenType.blockquote_marker, none)
}

fn list_item_token(level int) Token {
	return token_new(BlockTokenType.list_item_marker, IntTokenValue{
		number: level
	})
}

fn list_item_number_token(number int, level int) Token {
	return token_new(BlockTokenType.list_item_number, ItemNumberTokenValue{
		number: number,
		level:  level
	})
}

fn code_block_open_token(lang string) Token {
	return token_new(BlockTokenType.code_block_open, StringTokenValue{
		text: lang
	})
}

fn code_block_close_token() Token {
	return token_new(BlockTokenType.code_block_close, none)
}

fn horizontal_rule_token() Token {
	return token_new(BlockTokenType.horizontal_rule, none)
}

// Pomocné funkce pro InlineTokenType

fn text_token(text string) Token {
	return token_new(InlineTokenType.text, StringTokenValue{
		text: text
	})
}

fn variable_token(name string, is_html bool) Token {
	return token_new(InlineTokenType.variable, VariableTokenValue{
		name: 	 name
		is_html: is_html
	})
}

fn emphasis_token(is_open bool) Token {
	return token_new(InlineTokenType.emphasis_marker, BoolTokenValue{
		is: is_open
	})
}

fn strong_token(is_open bool) Token {
	return token_new(InlineTokenType.strong_marker, BoolTokenValue{
		is: is_open
	})
}

fn code_span_token(is_open bool) Token {
	return token_new(InlineTokenType.code_span, BoolTokenValue{
		is: is_open
	})
}

fn link_start_token() Token {
	return token_new(InlineTokenType.link_start, none)
}

fn link_end_token() Token {
	return token_new(InlineTokenType.link_end, none)
}

fn url_start_token() Token {
	return token_new(InlineTokenType.url_start, none)
}

fn url_end_token() Token {
	return token_new(InlineTokenType.url_end, none)
}

fn image_token() Token {
	return token_new(InlineTokenType.image_marker, none)
}

fn escape_token() Token {
	return token_new(InlineTokenType.escape, none)
}
