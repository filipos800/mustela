module option_parser

type Handler = fn(?string)

struct Flag {
	short 			string
	long  			?string
	handler 		?Handler
	placeholder ?string
	description string
}

@[heap]
struct OptionParser {
	banner string

mut:
	flags []Flag
}

pub fn new(banner string) &OptionParser {
	return &OptionParser{
		banner: banner
		flags: []Flag{}
	}
}

pub fn (mut self OptionParser) on(
	short_flag string, long_flag ?string,
	placeholder ?string, description string,
	handler Handler)
{
	self.flags << Flag{
		short: short_flag
		long: long_flag
		placeholder: placeholder
		handler: handler
		description: description
	}
}

pub fn (self &OptionParser) parse(args []string) {
	for i := 0; i < args.len; i++ {
		arg := args[i]
		for flag in self.flags {
			is_match_short := arg == flag.short
			is_match_long  := if flag.long == none { false } else { arg == flag.long }

			if is_match_short || is_match_long {
				mut val := ""
				if placeholder := flag.placeholder {
					if i + 1 < args.len {
						val = args[i + 1]
						i++
					} else {
						eprintln("Chyba: Flag ${arg} vyžaduje argument <${placeholder}>")
						return
					}
				}
				
				if handler := flag.handler {
					value := if val == "" { none } else { val }
					handler(value)
				}
			}
		}
	}
}

pub fn (self &OptionParser) help() string {
	mut out := self.banner
	if !out.ends_with('\n') { out += '\n' }

	for flag in self.flags {
		// Sestavení levého sloupce (flagy)
		mut line := "  ${flag.short}"
		if long := flag.long {
			line += ", ${long}"
		}
		
		if placeholder := flag.placeholder {
			line += " <${placeholder}>"
		}

		padding := 30 - line.len
		if padding > 0 {
			line += " ".repeat(padding)
		} else {
			line += "\n" + " ".repeat(30)
		}

		line += flag.description
		out += line + "\n"
	}
	
	return out
}

pub fn (self &OptionParser) help_handler(_ ?string) {
	println(self.help())
	exit(0)
}
