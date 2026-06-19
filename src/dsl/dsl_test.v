module dsl

// import src.core
// import src.app as app_mod

fn test_dsl() {
	assert true
}

// fn test_dsl_config_data() {
// 	mut dsl := new()
// 	config_data := dsl.mu_to_config('meta do
// 	title: "Title test"
// end

// config do
// 	author: 		 "Filip Vrba"
// 	description: "Toto je test"
// 	author_url:	 "https://filipvrba-blog.vercel.app/"
// 	base_url:		 "http://localhost:8080"
// end
// ')

// 	accept := core.ConfigData{
//     title: 'Mustela'
//     description: 'Toto je test'
//     base_url: 'http://localhost:8080'
//     lang: 'cs'
//     date_format: 'DD. MM. YYYY'
//     theme: 'default'
//     generate_rss: true
// 		generate_sitemap: true
//     author: 'Filip Vrba'
//     author_url: 'https://filipvrba-blog.vercel.app/'
// 		id_headers: 'false'
// 	}
// 	assert config_data == accept
// }

// fn test_dsl_html() {
// 	mut dsl := new()
// 	config_data := dsl.mu_to_config('config do
// 	lang: 			 "cs-CZ"
// 	author: 		 "Filip Vrba"
// 	description: "Toto je test"
// end
// ')

// 	theme_data := dsl.mu_to_theme([
// 		core.FileContent{
// 			content: 'html as main do
// <!DOCTYPE html>
// <html lang="@lang">
// <head>
//   <meta charset="UTF-8">
//   <meta name="viewport" content="width=device-width, initial-scale=1.0">
//   <title>@title</title>
//   <meta name="description" content="@description">
//   <meta name="author" content="@author">
// </head>
// <body>
// @view
// </body>
// </html>
// end'
// 		}
// 	])

// 	mut ref_app := app_mod.new()
// 	html := dsl.mdmu_to_html(core.FileContent{
// 		filename: 'test.md'
// 		content: 'meta do
// 	title: Testovací ahoj
// end
// # Ahoj\nJak to jde'}, config_data, theme_data)

// 	accept := '<!DOCTYPE html>
// <html lang="cs-CZ">
// <head>
//   <meta charset="UTF-8">
//   <meta name="viewport" content="width=device-width, initial-scale=1.0">
//   <title>Testovací ahoj</title>
//   <meta name="description" content="Toto je test">
//   <meta name="author" content="Filip Vrba">
// </head>
// <body>
// <h1>Ahoj</h1>
// <p>Jak to jde</p>

// </body>
// </html>
// '
// 	assert html == accept
// }
