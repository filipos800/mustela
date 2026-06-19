module events

import src.core

pub struct EventBus {
mut:
	listeners map[string]map[string][]core.Handler
}


pub fn new_event_bus() &EventBus {
	return &EventBus{
		listeners: map[string]map[string][]core.Handler{}
	}
}

pub fn (mut bus EventBus) connect(branch string, event string, handler core.Handler) {
	if branch !in bus.listeners {
		bus.listeners[branch] = map[string][]core.Handler{}
	}

	if event !in bus.listeners[branch] {
		bus.listeners[branch][event] = []core.Handler{}
	}

	bus.listeners[branch][event] << handler
}

pub fn (mut bus EventBus) disconnect(branch string, event string, handler core.Handler) {
	if branch !in bus.listeners {
		return
	}

	if event !in bus.listeners[branch] {
		return
	}

	bus.listeners[branch][event] = bus.listeners[branch][event].filter(it != handler)
}

pub fn (bus &EventBus) emit(branch string, event string, data_option ?core.IEventData) {
	if branch !in bus.listeners {
		return
	}

	if event !in bus.listeners[branch] {
		return
	}
	
	for handler in bus.listeners[branch][event] {
		if data := data_option {
			handler(data)
		} else {
			handler(core.EventDataNone{})
		}
	}
}
