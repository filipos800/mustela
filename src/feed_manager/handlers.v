module feed_manager

import src.core

fn (self &FeedManager) connect(mut app core.IInit) {
	app.connect('feed_manager', 'article_update', self.handler_article_update)
	app.connect('feed_manager', 'article_remove', self.handler_article_remove)
	app.connect('feed_manager', 'feed_generate', self.handler_feed_generate)
}

fn (self &FeedManager) disconnect(mut app core.IFree) {
	app.disconnect('feed_manager', 'article_update', self.handler_article_update)
	app.disconnect('feed_manager', 'article_remove', self.handler_article_remove)
	app.disconnect('feed_manager', 'feed_generate', self.handler_feed_generate)
}

// === HANDLERS ===

fn (mut self FeedManager) handler_article_update(data core.IEventData) {
	if data is core.EventArticleUpdate {
		self.article_update(data.file_path, data.article)
	}
}

fn (mut self FeedManager) handler_article_remove(data core.IEventData) {
	if data is core.EventArticleRemove {
		self.article_remove(data.file_path)
	}
}

fn (mut self FeedManager) handler_feed_generate(data core.IEventData) {
	if data is core.EventFeedGenerate {
		if mut app := self.app {
			self.feed_generate(data.states, mut app)
		}
	}
}