module watcher

import time
import os
import src.core

fn watch_worker(mut self Watcher, batch_ch chan core.StatusFiles) {
	unsafe {
		C.fcntl(self.file_descriptor, 4, 2048)  // F_SETFL, O_NONBLOCK
	}

	mut buffer 						:= []u8{len: 16384}
	mut event_accumulator := []core.FileStatus{}
	mut last_event_time 	:= i64(0)
	batch_timeout 				:= i64(200)  // ms

	for {
		bytes_read := unsafe { C.read(self.file_descriptor, &buffer[0], buffer.len) }

		if bytes_read > 0 {
			mut offset := 0
			for offset < int(bytes_read) {
				event := unsafe { &C.inotify_event(&buffer[offset]) }
				
				if event.len > 0 {
					base_path := self.watch_descriptor[event.wd]
					name := unsafe { charptr(&buffer[offset + int(sizeof(C.inotify_event))]).vstring() }
					full_path := os.join_path(base_path, name)

					mut state := match true {
						(event.mask & in_create != 0) || (event.mask & in_moved_to != 0) { core.FileState.create }
						(event.mask & in_close_write != 0) { core.FileState.write }
						(event.mask & in_delete != 0) || (event.mask & in_moved_from != 0) { core.FileState.delete }
						else { core.FileState.none }
					}

					if state != core.FileState.none {
						event_accumulator << core.FileStatus{path: full_path, state: state}
						last_event_time = time.ticks()
						
						if event.mask & in_isdir != 0 && state == core.FileState.create {
							self.add_watch(full_path)
						}
					}
				}
				offset += int(sizeof(C.inotify_event)) + int(event.len)
			}
		}

		if event_accumulator.len > 0 {
			now := time.ticks()
			if now - last_event_time > batch_timeout {
				mut unique_map := map[string]core.FileState{}
				for e in event_accumulator {
					if e.path in unique_map {
						if unique_map[e.path] == .create {
							continue
						}
						if e.state == .delete {
							unique_map[e.path] = .delete
						}
					} else {
						unique_map[e.path] = e.state
					}
				}

				mut batch := core.StatusFiles{
					created: []string{}
					written: []string{}
					deleted: []string{}
				}
				for path, state in unique_map {
					match state {
						.create {
							batch.created << path
						}
						.write {
							batch.written << path
						}
						.delete {
							batch.deleted << path
						}
						else { }
					}
				}

				batch_ch <- batch
				event_accumulator.clear()
			}
		}

		// Malá pauza na CPU
		time.sleep(50 * time.millisecond)
	}
}
