module option_parser

fn test_option_parser_on_file() {
	file_handler := fn(value ?string) {
		if file := value {
			assert file == "config.json"
		} else {
			assert false
		}
	}

	mut parser := new("Tady je hlavní banner.\n\nOptions:\n")
	parser.on("-f", "--file", "FILE", "Tady je nějaký text pro file arg.", file_handler)
	parser.parse(["--file", "config.json"])
}

fn test_option_parser_on_helper() {
	file_handler := fn(_ ?string) {
	}

	mut parser := new("Tady je hlavní banner.\n\nOptions:")

	help_handler := fn [parser] (_ ?string) {
		assert parser.help() == "Tady je hlavní banner.

Options:
  -f, --file <FILE>           Tady je nějaký text pro file arg.
  -h, --help                  Zobrazí tuto nápovědu
"
	}

	parser.on("-f", "--file", "FILE", "Tady je nějaký text pro file arg.", fn(_ ?string) {})
	parser.on("-h", "--help", none, "Zobrazí tuto nápovědu", help_handler)
	parser.parse(["-h", "config.json"])
}
