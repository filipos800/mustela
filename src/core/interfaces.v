module core

pub interface IEventData{}

pub interface IModule {
mut:
	module_init(mut app IInit)
	module_free(mut app IFree)
	module_boot(mut app IBoot)
}

pub interface IInit {
	get_verbose() bool
mut:
	connect(string, string, Handler)
	set_verbose(bool)
}

pub interface IFree {
	get_verbose() bool
mut:
	disconnect(string, string, Handler)
}

pub interface IBoot {
	get_verbose() bool
mut:
	emit(string, string, ?IEventData)
}
