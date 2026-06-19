module main

import src.app
import src.dsl
import src.cli
import src.project
import src.loader
import src.writer
import src.watcher
import src.feed_manager
import src.registry

fn main() {
	mut ref_app := app.new()
	mut ref_dsl := dsl.new()
	mut ref_cli := cli.new(ref_app.version())
	mut ref_project := project.new()
	mut ref_loader	:= loader.new()
	mut ref_writer  := writer.new()
	mut ref_watcher := watcher.new()
	mut ref_feed_manager := feed_manager.new()
	mut ref_registry		 := registry.new()

	ref_app.add(mut ref_cli)
	ref_app.add(mut ref_dsl)
	ref_app.add(mut ref_feed_manager)
	ref_app.add(mut ref_registry)
	ref_app.add(mut ref_project)
	ref_app.add(mut ref_loader)
	ref_app.add(mut ref_writer)
	ref_app.add(mut ref_watcher)
	ref_app.module_run()

	defer {
		ref_app.module_free()
	}
}
