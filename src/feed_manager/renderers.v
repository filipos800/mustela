module feed_manager

import strings
import json
import src.core

pub fn (self &FeedManager) sitemap_render() string {
	mut sb := strings.new_builder(1024)
	sb.write_string('<?xml version="1.0" encoding="UTF-8"?>\n')
	sb.write_string('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n')

	for _, article in self.articles {
		sb.write_string('  <url>\n')
		sb.write_string('    <loc>${article.url}</loc>\n')
		sb.write_string('    <lastmod>${article.date}</lastmod>\n')
		sb.write_string('  </url>\n')
	}

	sb.write_string('</urlset>')
	return sb.str()
}

pub fn (self &FeedManager) robots_render(base_url string, sitemap_file string) string {
	mut sb := strings.new_builder(128)
	sb.write_string('User-agent: *\n')

	if sitemap_file == '' {
		sb.write_string('Disallow: /')
	} else {
		sb.write_string('Allow: /\n')
		sb.write_string('\n')

		url := '${base_url.trim_right('/')}/$sitemap_file'
		sb.write_string('Sitemap: $url')
	}

	return sb.str()
}

pub fn (self &FeedManager) rss_render(title string, description string, base_url string) string {
	mut sb := strings.new_builder(2048)
	head_title := core.html_escape(title)
	head_desc	 := core.html_escape(description)

	sb.write_string('<?xml version="1.0" encoding="UTF-8" ?>\n')
	sb.write_string('<rss version="2.0">\n<channel>\n')
	sb.write_string('  <title>$head_title</title>\n')
	sb.write_string('  <link>$base_url</link>\n')
	sb.write_string('  <description>$head_desc</description>\n')

	for _, article in self.articles {
		article_title := core.html_escape(article.title)
		article_desc	:= core.html_escape(article.description)

		sb.write_string('    <item>\n')
		sb.write_string('      <title>$article_title</title>\n')
		sb.write_string('      <link>${article.url}</link>\n')
		sb.write_string('      <description>$article_desc</description>\n')
		sb.write_string('      <pubDate>${article.rss_date}</pubDate>\n')
		sb.write_string('    </item>\n')
	}

	sb.write_string('</channel>\n</rss>')
	return sb.str()
}

pub fn (self &FeedManager) json_render() string {
	return json.encode_pretty(self.articles)
}
