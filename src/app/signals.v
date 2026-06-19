module app

import os
import core

fn (self &App) signal_handles() {
	os.signal_opt(os.Signal.int, self.cleanup_and_exit) or {
		core.error_puts(err.str())
	}
}

fn (mut self App) cleanup_and_exit(sig os.Signal) {
	println('')
	core.warning_puts('Terminated by signal  2 (SIGINT)')
	self.module_free()
	exit(0)
}
