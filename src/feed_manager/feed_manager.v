module feed_manager

import os
import src.core

@[heap]
struct FeedManager {
mut:
	app ?core.IBoot
	articles map[string]&core.Article
}

pub fn new() &FeedManager {
	return &FeedManager{
		articles: map[string]&core.Article{}
	}
}

fn (mut self FeedManager) module_init(mut app core.IInit) {
	if app.get_verbose() { core.info_puts("FeedManager Init") }

	self.connect(mut app)
}

fn (mut self FeedManager) module_free(mut app core.IFree) {
	if app.get_verbose() { core.info_puts("FeedManager Free") }

	self.articles.clear()

	self.disconnect(mut app)
}

fn (mut self FeedManager) module_boot(mut app core.IBoot) {
	if app.get_verbose() { core.info_puts("FeedManager Boot") }

	self.app = app
}

fn (mut self FeedManager) article_update(file_path string, article &core.Article) {
	self.articles[file_path] = article
}

fn (mut self FeedManager) article_remove(file_path string) {
	self.articles.delete(file_path)
}

fn (self &FeedManager) feed_generate(states core.FeedStates, mut app core.IBoot) {
	sitemap_path := 'sitemap.xml'
	rss_path     := 'feed.xml'
	json_path    := 'articles.json'
	robots_path	 := 'robots.txt'

	mut generate_files := []core.FileContent{}
	mut to_delete := [
		os.join_path(states.output_dir, sitemap_path),
		os.join_path(states.output_dir, rss_path),
		os.join_path(states.output_dir, json_path),
		os.join_path(states.output_dir, robots_path)
	]

	if states.is_generate_sitemap {
		generate_files << core.FileContent{
			filename: sitemap_path
			content: self.sitemap_render()
		}
		to_delete = self.get_filtered_array(to_delete, states.output_dir, sitemap_path)
	}

	if states.is_generate_robots {
		sitemap_file := if states.is_generate_sitemap { sitemap_path } else { '' }

		generate_files << core.FileContent{
			filename: robots_path
			content: self.robots_render(states.base_url, sitemap_file)
		}
		to_delete = self.get_filtered_array(to_delete, states.output_dir, robots_path)
	} else {
		if states.is_generate_sitemap {
			to_delete = self.get_filtered_array(to_delete, states.output_dir, robots_path)

			if core.get_is_watch(mut app) {
				core.watch_warning_puts('Feed: $robots_path generation skipped (manual mode)')
			} else {
				core.warning_puts('Feed: $robots_path generation skipped (manual mode)')
			}
		}
	}

	if states.is_generate_rss {
		generate_files << core.FileContent{
			filename: rss_path
			content: self.rss_render(states.title, states.description, states.base_url)
		}
		to_delete = self.get_filtered_array(to_delete, states.output_dir, rss_path)
	}
	if states.is_generate_json {
		generate_files << core.FileContent{
			filename: json_path
			content: self.json_render()
		}
		to_delete = self.get_filtered_array(to_delete, states.output_dir, json_path)
	}

	if generate_files.len > 0 {
		if app.get_verbose() {
			for file in generate_files {
				core.info_puts('Feed: dynamic generation for "${file.filename}"')
			}
		}

		core.write_all_contents(generate_files, states.output_dir, mut app)
	}

	if to_delete.len > 0 {
		if app.get_verbose() {
			for path in to_delete {
				core.info_puts('Feed: cleanup obsolete file "${path}"')
			}
		}

		core.delete_files(to_delete, states.output_dir, mut app)
	}
}

fn (self &FeedManager) get_filtered_array(
	array_strings []string,
	output_dir string,
	value_ignored string) []string
{
	return array_strings.filter(it != os.join_path(output_dir, value_ignored))
}
