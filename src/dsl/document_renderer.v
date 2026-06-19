module dsl

import src.core

@[heap]
struct DocumentRenderer {
mut:
  html_renderer &HtmlRenderer
  config_data   ?core.ConfigData
}

fn document_renderer_new(document ?core.Document, config_data ?core.ConfigData) &DocumentRenderer {
	mut tr := unsafe { &TemplateRenderer(nil) }

  return &DocumentRenderer{
    html_renderer: html_renderer_new(document, mut tr) 
    config_data: config_data
  }
}

fn (mut self DocumentRenderer) reset(document ?core.Document, config_data ?core.ConfigData) {
  self.html_renderer.reset(document)
  self.config_data = config_data
}

fn (mut self DocumentRenderer) render_modular(mut tr TemplateRenderer, filename_mdmu string) (string, &core.Article) {
  mut meta_result := self.get_meta_data(tr)

  self.html_renderer.template_renderer = tr
  tr.html_renderer = self.html_renderer

  self.html_renderer.set_variables(meta_result.raw)
  
  for k, v in meta_result.raw {
    tr.variables[k] = v
  }
  tr.variables['filename'] = core.file_path_witout_extension(filename_mdmu)

  article_filename := if tr.variables['filename'] == 'index' { '' } else { tr.variables['filename'] }
  article_base := meta_result.raw['base_url'].trim_right('/')
  article_path := article_filename.trim_left('/')
  article_full_url := '${article_base}/${article_path}'
  article := &core.Article{
    title:       meta_result.raw['title']
    filename:    tr.variables['filename']
    url:         article_full_url
    date:        core.lastmod_date()
    rss_date:    core.rss_date()
    description: meta_result.raw['description']
    variables:   meta_result.article.move()
  }
  
  return tr.render_block(meta_result.raw['index']), article
}

fn (self &DocumentRenderer) get_meta_data(template_renderer &TemplateRenderer) core.MetaResult {
  mut raw_vars     := map[string]string{}
  mut article_vars := map[string]string{}

  // Priorita 1: Základní téma
  if base := template_renderer.base_theme {
    for k, v in base.variables {
      raw_vars[k] = v
    }
  }

  // Priorita 2: Globální config (lang, author...)
  if config := self.config_data {
    if raw_vars['lang'] == ''        { raw_vars['lang'] = config.lang }
    if raw_vars['title'] == ''       { raw_vars['title'] = config.title }
    if raw_vars['description'] == '' { raw_vars['description'] = config.description }
    if raw_vars['author'] == ''      { raw_vars['author'] = config.author }
    if raw_vars['author_url'] == ''  { raw_vars['author_url'] = config.author_url }
    if raw_vars['base_url'] == ''    { raw_vars['base_url'] = config.base_url }
    if raw_vars['id_headers'] == ''  { raw_vars['id_headers'] = config.id_headers }
    if raw_vars['index'] == ''       { raw_vars['index'] = config.index }

    raw_vars['date_now'] = core.date_now(config.date_format)
  }

  // Priorita 3: Metadata přímo v souboru (přebíjí vše)
  if document := self.html_renderer.document {
    for child in document.children {
      if child is core.MetaNode {
        for k, v in child.data {
          raw_vars[k] = v
          article_vars[k] = v
        }
        break
      }
    }
  }

  return core.MetaResult{ raw: raw_vars, article: article_vars }
}
