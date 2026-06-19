module core

pub struct EventDataNone {}

pub struct ConfigData {
pub:
	title 			 string
	description  string
	base_url 		 string

	lang 				string
	date_format string

	theme 				   string
	generate_rss	   bool
	generate_sitemap bool
	generate_robots  bool
	generate_json		 bool

	author 		 string
	author_url string

	id_headers string
	index			 string
}

@[heap]
pub struct ThemeData {
pub:
	templates map[string]HtmlBlockNode
	variables map[string]string
pub mut:
	dir_path	string
}

pub struct FileContent {
pub:
	filename string
	content  string
}

pub struct FileStatus {
pub:
	path 	string
	state FileState
}

pub struct StatusFiles {
pub mut:
	created []string
	written []string
	deleted []string
}

pub struct ProjectFolderPaths {
pub:
	theme 	string
	config 	string
	content string
}

pub struct MetaResult {
pub mut:
	raw 		map[string]string
	article map[string]string
}

@[heap]
pub struct Article {
pub:
	title    		string
	filename		string
	url    			string
	date     		string
	rss_date		string
	description string
	variables		map[string]string
}

pub struct FeedStates {
pub:
	is_generate_rss 		bool
	is_generate_sitemap bool
	is_generate_robots	bool
	is_generate_json		bool
	title 			string
	description string
	base_url 		string
	output_dir	string
}

@[heap]
pub struct PresetFiles {
pub:
	files []FileContent
}

// === EVENTS ===

pub struct EventMdmuToHtml {
pub:
	file_mdmu	  FileContent
	config_data ?ConfigData
	theme_data	?&ThemeData
	callback 		?fn(string)
}

pub struct EventMuToConfig {
pub:
	content_mu string
	callback 	 ?fn(ConfigData)
}

pub struct EventMuToTheme {
pub:
	mu_contents []FileContent
	callback 	  ?fn(&ThemeData)
}

pub struct EventGetContent {
pub:
	path		 string
	callback ?fn(string)
}

pub struct EventGetAllContents {
pub:
	dir_path  string
	extension string
	is_info		bool
	callback  ?fn([]FileContent)
}

pub struct EventGetFileContents {
pub:
	file_paths  []string
	folder_path string
	callback    ?fn([]FileContent)
}

pub struct EventGetConfigFile {
pub:
	callback ?fn(string)
}

pub struct EventIsBuild {
pub:
	callback ?fn(bool)
}

pub struct EventIsWatch {
pub:
	callback ?fn(bool)
}

pub struct EventIsInit {
pub:
	callback ?fn(bool)
}

pub struct EventGetInputDir {
pub:
	callback ?fn(string)
}

pub struct EventGetOutputDir {
pub:
	callback ?fn(string)
}

pub struct EventGetThemeDir {
pub:
	callback ?fn(string)
}

pub struct EventGetPresetName {
pub:
	callback ?fn(string)
}

pub struct EventWriteAllContents {
pub:
	files		 []FileContent
	dir_path string
}

pub struct EventDeleteFiles {
pub:
	base_dir	 string
	file_paths []string
}

pub struct EventWatcherRun {
pub:
	folder_paths []string
}

pub struct EventGetProjectFolders {
pub:
	callback ?fn(ProjectFolderPaths)
}

pub struct EventWatchState {
pub:
	files StatusFiles
}

pub struct EventArticleUpdate {
pub:
	file_path string
	article		&Article
}

pub struct EventArticleRemove {
pub:
	file_path string
}

pub struct EventFeedGenerate {
pub:
	states FeedStates
}

pub struct EventSyncPreset {
pub:
	preset_name string
}
