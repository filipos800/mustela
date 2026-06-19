module core

import os

pub fn get_default_theme_data(dir_path string, is_verbose bool) &ThemeData {
	if is_verbose {
		info_puts('Using internal fallback theme.')
	}

	return &ThemeData{
    templates: {
			'main': HtmlBlockNode{
        name: 'main'
        children: [
					TextNode{
            text: '<!DOCTYPE html>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '<html lang="'
            is_raw: true
        	},
					VariableNode{
            name: 'lang'
            is_html: false
        	},
					TextNode{
            text: '">'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '<head>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  <meta charset="UTF-8">'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  <meta name="viewport" content="width=device-width, initial-scale=1.0">'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  <title>'
            is_raw: true
        	},
					VariableNode{
            name: 'title'
            is_html: false
        	},
					TextNode{
            text: '</title>'
            is_raw: true
        	},
					TextNode{
            text: ""
            is_raw: true
        	},
					TextNode{
            text: '</head>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '<body>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  <nav>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '    <a href="/">'
            is_raw: true
        	},
					VariableNode{
            name: 'title'
            is_html: false
        	},
					TextNode{
            text: '</a>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  </nav>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  '
            is_raw: true
        	},
					VariableNode{
            name: 'view'
            is_html: false
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  <footer>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '    Mustela v'
            is_raw: true
        	},
					VariableNode{
            name: 'version'
            is_html: false
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '  </footer>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '</body>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	},
					TextNode{
            text: '</html>'
            is_raw: true
        	},
					TextNode{
            text: "\n"
            is_raw: true
        	}
				]
    	}
		}
    variables: {'index': 'main', 'version': '1.0.0-alpha'}
		dir_path: dir_path
	}
}

pub fn get_preset_vanilla_files(
	input_dir string,
	output_dir string,
	config_file_path string,
	theme_path string,
	is_verbose bool
) &PresetFiles
{

	preset_files := &PresetFiles{
		files: [
			core.FileContent{
				filename: config_file_path
				content: '##
# This is a configuration file containing the default keys.
# To activate a key, simply remove the -.

config do
-  title:             ""
-  description:       ""
-  base_url:          ""
  lang:              en
-  date_format:       ""
-  theme:             ""
-  author:            ""
-  author_url:        ""
-  id_headers:        false
-  index:             ""
-  generate_sitemap:  true
-  generate_robots:   true
-  generate_rss:      true
-  generate_json:     false
end
'
			},
			core.FileContent{
				filename: os.join_path(input_dir, 'index.md')
				content: '# Hello Mustela'
			}
			core.FileContent{
				filename: os.join_path(output_dir, 'public', 'favicon.svg')
				content: '<?xml version="1.0" encoding="UTF-8"?>
<svg version="1.1" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  <!-- Medvěd -->
  <path d="M0 0 C0.88 0.84 1.76 1.68 2.66 2.55 C6.21 5.53 9.78 5.85 14.3 6.03 C15.49 6.11 15.49 6.11 16.7 6.19 C19.24 6.36 21.77 6.49 24.31 6.62 C59.77 8.63 90.54 16.22 117 41 C118.45 42.29 119.91 43.59 121.37 44.87 C121.98 45.4 122.58 45.94 123.21 46.49 C125.02 48.06 125.02 48.06 127.22 49.57 C127.81 50.04 128.39 50.51 129 51 C129 51.66 129 52.32 129 53 C129.58 53.27 130.16 53.55 130.76 53.83 C132.9 54.94 134.78 56.17 136.75 57.56 C140.97 60.42 145.34 62.91 149.81 65.37 C169.01 76.05 169.01 76.05 170.98 79.95 C171.03 87.96 158.4 99.16 153 105 C149.8 108.19 146.51 111.16 143 114 C142.39 114.5 141.78 115 141.16 115.51 C130.82 123 114.21 124.06 101.89 126.63 C54.39 132.92 54.39 132.92 15 154 C-5.02 186 -7.25 230.48 -11 267 C-13.78 263.38 -15.95 259.55 -18.12 255.56 C-32.11 230.37 -51.74 206.76 -80.23 198 C-104.2 191.76 -126.9 196.25 -148.23 208.41 C-154.32 212.03 -159.69 216.3 -165 221 C-165.7 221.57 -166.4 222.14 -167.13 222.73 C-172.91 227.49 -177.43 233.08 -182 239 C-182.42 239.53 -182.84 240.06 -183.27 240.6 C-209.74 274.01 -220.6 314.64 -227 356 C-229.59 354.7 -229.7 353.71 -230.73 351.04 C-231.05 350.21 -231.38 349.37 -231.71 348.51 C-232.05 347.6 -232.39 346.68 -232.75 345.75 C-233.1 344.8 -233.45 343.86 -233.82 342.89 C-255.82 283.17 -254.4 217.14 -228 159 C-216.23 134.11 -201.08 111.82 -182 92 C-181.44 91.42 -180.89 90.85 -180.33 90.26 C-172.95 82.63 -165.45 75.43 -157 69 C-156.3 68.46 -155.61 67.93 -154.9 67.39 C-145.97 60.57 -137.07 54.08 -127.17 48.74 C-124.79 47.43 -122.54 46.08 -120.26 44.61 C-100.73 32.3 -77.84 24.29 -55.75 17.97 C-52.86 17.31 -52.86 17.31 -52 15 C-52.66 15 -53.32 15 -54 15 C-55.66 13.11 -57.18 11.25 -58.68 9.25 C-59.33 8.44 -59.33 8.44 -59.98 7.61 C-62.99 3.64 -62.99 3.64 -63.02 0.8 C-59.84 -4.77 -51.81 -7.87 -46 -10 C-29.45 -14.05 -14.0 -8.85 0 0 Z" fill="#F16C21" transform="translate(291,49)"/>
  <!-- Písmeno M -->
  <path d="M0 0 C2.51 2.51 2.25 3.35 2.27 6.83 C2.28 7.84 2.29 8.85 2.3 9.89 C2.3 11.55 2.3 11.55 2.3 13.24 C2.3 14.38 2.31 15.52 2.31 16.7 C2.32 20.42 2.32 24.15 2.31 27.87 C2.3 29.76 2.3 29.76 2.3 31.69 C2.26 49.63 2.02 67.27 -1 85 C-1.16 85.99 -1.32 86.98 -1.48 88 C-5.2 110.17 -11.81 132.41 -23 152 C-23.35 152.63 -23.71 153.27 -24.07 153.93 C-28.96 162.66 -34.35 170.48 -41 178 C-41.87 179.03 -42.75 180.07 -43.63 181.1 C-59.85 199.83 -81.5 212.22 -104 222 C-104.33 222 -104.66 222 -105 222 C-104.48 211.62 -103.3 201.5 -101.6 191.25 C-101.36 189.79 -101.12 188.33 -100.88 186.87 C-100.26 183.05 -99.63 179.24 -99.0 175.43 C-98.49 172.36 -97.99 169.29 -97.49 166.21 C-95.09 151.46 -92.62 136.71 -90 122 C-97.33 127.59 -104.01 133.66 -110.64 140.07 C-111.3 140.7 -111.97 141.34 -112.65 142 C-113.25 142.57 -113.84 143.15 -114.46 143.75 C-116 145 -116 145 -118 145 C-118 145.66 -118 146.32 -118 147 C-119.48 148.48 -119.48 148.48 -121.53 150.18 C-125.63 153.67 -129.58 157.3 -133.5 161 C-134.52 161.96 -134.52 161.96 -135.57 162.94 C-139.09 166.25 -142.59 169.56 -146.1 172.88 C-154.52 180.85 -163.11 188.55 -172 196 C-173.14 196.96 -174.28 197.92 -175.43 198.89 C-186.27 208 -186.27 208 -190.06 208 C-202.97 205.61 -213.71 193.25 -220.96 183.16 C-226.77 174.11 -230.11 164.29 -233 154 C-233.22 153.21 -233.45 152.43 -233.68 151.62 C-234.13 150.08 -234.56 148.54 -235 147 C-235.66 147 -236.32 147 -237 147 C-237.23 147.52 -237.47 148.04 -237.71 148.58 C-239.05 151.1 -240.63 153.38 -242.27 155.71 C-258.55 179.04 -271.38 211.61 -266.39 240.52 C-265.5 244.23 -264.64 247.74 -262.89 251.14 C-262 253 -262 253 -262 256 C-287.97 256.53 -311.77 256.56 -336 246 C-337.04 245.54 -338.08 245.09 -339.16 244.63 C-350.29 239.43 -361.34 231.76 -370 223 C-370.51 222.49 -371.03 221.99 -371.56 221.47 C-373.74 217.71 -373.44 214.16 -373.43 209.89 C-373.44 208.54 -373.44 208.54 -373.45 207.16 C-373.46 204.23 -373.45 201.3 -373.43 198.37 C-373.43 197.37 -373.43 196.38 -373.42 195.35 C-373.36 179.59 -372.53 164.41 -369 149 C-368.8 148.15 -368.61 147.3 -368.41 146.43 C-360.18 111.62 -340.61 79.4 -310 60 C-292 49.11 -274.76 42.19 -253.37 46.12 C-239.01 49.85 -227.35 57.46 -217 68 C-216.3 68.64 -215.61 69.29 -214.89 69.96 C-198.48 85.51 -188.22 106.69 -179 127 C-176.68 124.85 -175.12 122.73 -173.57 120 C-173.11 119.2 -172.65 118.4 -172.18 117.58 C-171.68 116.73 -171.19 115.88 -170.68 115 C-162.82 101.62 -153.63 89.22 -143.81 77.22 C-142.45 75.56 -141.12 73.87 -139.81 72.18 C-139.09 71.25 -138.36 70.32 -137.62 69.37 C-136.97 68.53 -136.33 67.69 -135.66 66.83 C-135.11 66.23 -134.56 65.62 -134 65 C-133.34 65 -132.68 65 -132 65 C-131.73 64.4 -131.46 63.81 -131.18 63.2 C-129.99 60.99 -128.79 59.55 -127.02 57.79 C-126.43 57.2 -125.84 56.61 -125.23 56.01 C-124.62 55.41 -124.0 54.8 -123.37 54.18 C-122.48 53.3 -122.48 53.3 -121.58 52.39 C-90.02 21.14 -45.92 -4.04 0 0 Z" fill="#2E343D" transform="translate(457,217)"/>
  <!-- Oko -->
  <path d="M0 0 C12.09 -0.51 30.76 -0.62 41 7 C41.75 9.63 41.75 9.63 42 12 C40.73 12.98 39.46 13.96 38.18 14.93 C37.47 15.48 36.77 16.02 36.04 16.58 C30.99 20.07 24.85 19.96 19 19 C14.82 16.87 11.47 14.12 8 11 C7.18 10.27 6.37 9.54 5.53 8.79 C1.59 5.05 1.59 5.05 0 3 C0 2.01 0 1.02 0 0 Z" fill="#FDFAF8" transform="translate(335,100)"/>
</svg>'
			},
			core.FileContent{
				filename: os.join_path(theme_path, 'main.mu')
				content: 'html as main do
<!DOCTYPE html>
<html lang="@lang">
  <head>
    <meta charset="UTF-8" />
    <link rel="icon" type="image/svg+xml" href="public/favicon.svg" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>@title</title>
  </head>
  <body>
    <main>
      <article>
        @view
      </article>
    </main>
  </body>
</html>
end'
			}
		]
	}

	if is_verbose && preset_files.files.len > 0 {
		unsafe {
			result_ptr := voidptr(&preset_files.files[0])
			core.info_puts('Preset "Vanilla" injected | files: ${preset_files.files.len} | start_ptr: $result_ptr')
		}
	}

	return preset_files
} 
