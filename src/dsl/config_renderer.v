module dsl

import src.core

struct ConfigRenderer {
	document core.Document
}

fn config_renderer_new(document core.Document) ConfigRenderer {
	return ConfigRenderer{
		document: document
	}
}

fn (self ConfigRenderer) render() core.ConfigData {
	return self.get_config_data()
}

fn (self ConfigRenderer) get_config_data() core.ConfigData {
	default_lang  		   	   := 'cs'
	default_site_title 	 	   := 'Mustela'
	default_generate_rss 	   := 'true'
	default_generate_sitemap := 'true'
	default_generate_robots	 := 'true'
	default_generate_json		 := 'false'
	default_theme				 	   := 'default'
	default_date_format		   := 'DD. MM. YYYY'
	default_id_headers		   := 'false'
	default_index						 := 'main'

	for child in self.document.children {
		if child is core.ConfigNode {
			generate_rss 	 	 := child.data['generate_rss'] or { default_generate_rss }
			generate_sitemap := child.data['generate_sitemap'] or { default_generate_sitemap }
			generate_robots  := child.data['generate_robots'] or { default_generate_robots }
			generate_json 	 := child.data['generate_json'] or { default_generate_json }

			return core.ConfigData{
				title: 		  			child.data['title'] or { default_site_title }
				description: 			child.data['description'] or { '' }
				base_url: 		 		child.data['base_url'] or { '' }

				lang: 		 				child.data['lang'] or { default_lang }
				date_format: 			child.data['date_format'] or { default_date_format }

				theme: 		 				child.data['theme'] or { default_theme }
				generate_rss: 		generate_rss == 'true'
				generate_sitemap: generate_sitemap == 'true'
				generate_robots:	generate_robots == 'true'
				generate_json:		generate_json == 'true'

				author: 		 			child.data['author'] or { '' }
				author_url: 			child.data['author_url'] or { '' }

				id_headers:				child.data['id_headers'] or { default_id_headers }
				index:						child.data['index'] or { default_index }
			}
		}
	}

	return core.ConfigData{
		title: 				 		default_site_title
		lang: 						default_lang
		generate_rss: 		default_generate_rss == 'true'
		generate_sitemap: default_generate_sitemap == 'true'
		generate_robots:	default_generate_robots == 'true'
		generate_json:		default_generate_json == 'true'
		theme:						default_theme
		date_format:			default_date_format
		id_headers:				default_id_headers
		index:						default_index
	}
}
