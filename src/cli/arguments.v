module cli

import src.option_parser

@[heap]
struct Arguments {
	version string
mut:
	commands map[string]bool
	options  map[string]string
}

fn new_arguments(args []string, version string) &Arguments {
	mut arguments := &Arguments{
		version: version
		commands: {
			'build': false
			'watch': false
			'init':  false
		}
		options: {
			'input': 	 './content'
			'output':  './dist'
			'theme':	 './theme'
			'config':  './config/mustela.mu'
			'verbose': 'false'
			'preset':  'vanilla'
		}
	}

	mut parser := option_parser.new("Mustela 🦦 - Engineered for the Unforgiving.\n" +
															"Independent, zero-dependency engine for autonomous publishing.\n\n" +
															"USAGE:\n  mustela [COMMAND] [OPTIONS]\n\n" +
															"COMMANDS:\n")

	// Command
	parser.on("init", none, none, "Initialize a new project from a predefined scaffolding template.", arguments.init_handler)
	parser.on("build", none,  none,  "Generate HTML files from Markdown content", arguments.build_handler)
	parser.on("watch", none, none, "Watch for changes and rebuild automatically", arguments.watch_handler)
	parser.on("version", none, none, "Print version information and exit\n\nOPTIONS:", arguments.version_handler)

	// Options
	parser.on("-i", "--input",  "DIR",  "Input directory for Markdown files (default: ${arguments.options['input']})", arguments.input_handler)
	parser.on("-o", "--output", "DIR",  "Output directory for generated HTML (default: ${arguments.options['output']})", arguments.output_handler)
	parser.on("-t", "--theme", "DIR", "Path to theme directory (default: ${arguments.options['theme']})", arguments.theme_handler)
	parser.on("-c", "--config", "FILE", "Path to config (default: ${arguments.options['config']})", arguments.config_handler)
	parser.on("-p", "--preset", "NAME", "Select project preset (vanilla, vite) (default: ${arguments.options['preset']})", arguments.preset_handler)
	parser.on("-v", "--verbose", none, "Enable detailed logging", arguments.verbose_handler)
	parser.on("-h", "--help", none, "Show this help message and exit", parser.help_handler)
	parser.parse(args)

	return arguments
}

// Commands

fn (self &Arguments) is_build() bool {
	return self.commands['build']
}

fn (self &Arguments) is_watch() bool {
	return self.commands['watch']
}

fn (self &Arguments) is_init() bool {
	return self.commands['init']
}

// Options

fn (self &Arguments) is_verbose() bool {
	return self.options['verbose'] == 'true'
}

fn (self &Arguments) config_file() string {
	return self.options['config']
}

fn (self &Arguments) input_dir() string {
	return self.options['input']
}

fn (self &Arguments) output_dir() string {
	return self.options['output']
}

fn (self &Arguments) theme_dir() string {
	return self.options['theme']
}

fn (self &Arguments) preset_name() string {
	return self.options['preset']
}

// Command handlers
fn (mut self Arguments) init_handler(_ ?string) {
	self.commands['init'] = true
}

fn (mut self Arguments) build_handler(_ ?string) {
	self.commands['build'] = true
}

fn (mut self Arguments) watch_handler(_ ?string) {
	self.commands['watch'] = true
}

fn (self &Arguments) version_handler(_ ?string) {
	println(self.version)
	exit(0)
}

// Options handlers

fn (mut self Arguments) input_handler(value ?string) {
	if input_dir := value {
		self.options['input'] = input_dir
	}
}

fn (mut self Arguments) output_handler(value ?string) {
	if output_dir := value {
		self.options['output'] = output_dir
	}
}

fn (mut self Arguments) theme_handler(value ?string) {
	if theme_dir := value {
		self.options['theme'] = theme_dir
	}
}

fn (mut self Arguments) config_handler(value ?string) {
	if config_file := value {
		self.options['config'] = config_file
	}
}

fn (mut self Arguments) verbose_handler(_ ?string) {
	self.options['verbose'] = 'true'
}

fn (mut self Arguments) preset_handler(value ?string) {
	if preset_name := value {
		self.options['preset'] = preset_name
	}
}
