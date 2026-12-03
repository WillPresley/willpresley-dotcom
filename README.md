# willpresley-dotcom

Source code for [https://willpresley.com](https://willpresley.com), a static personal site built with Jekyll.

## Contents

- [Overview](#overview)
- [Tech Stack](#tech-stack)
- [Repository Layout](#repository-layout)
- [Local Development](#local-development)
- [CI/CD Workflows](#cicd-workflows)
- [Content Workflow](#content-workflow)
- [Styling, Scripts, and Plugins](#styling-scripts-and-plugins)
- [Server and Deployment Notes](#server-and-deployment-notes)
- [License](#license)

## Overview

- Blog with Markdown posts and generated tag archive pages (`/blog/tag/:name/`)
- Projects collection (`/projects/:name/`)
- Custom Jekyll plugins for Subresource Integrity (SRI) hashes, RSS filtering, and automatic image attributes
- Dart Sass (`@use`) stylesheets compiled to `css/*.min.css`
- Client-side theme switching (System, Dark, Light) using CSS custom properties and `data-theme`
- RSS (`feed.xml`), JSON Feed (`feed.json`), and XML sitemap (`sitemap.xml`)
- Isso comments and Fathom Analytics integration

## Tech Stack

- Ruby (3.3+) and Jekyll (`~> 4.3`)
- Liquid templates (`_layouts/`, `_includes/`)
- SCSS (`_sass/`) compiled with `sass-embedded`
- Vanilla JavaScript (`js/`)
- Minitest, Nokogiri, and HTML-Proofer (`test/`)

Primary site configuration lives in `_config.yml`.

## Repository Layout

- `_config.yml`: Site metadata, collections, plugins, and sitemap configuration
- `index.html`, `about.md`, `blog.md`, `projects.md`, `uses.md`, `404.md`: Top-level pages
- `blog/_posts/`: Blog post Markdown files (`YYYY-MM-DD-title.md`)
- `_projects/`: Project collection entries
- `_layouts/`: Page, post, tag archive, and project templates
- `_includes/`: Shared partials (head metadata, navigation, footer, analytics, comments)
- `_plugins/`: Custom Ruby plugins (`sri.rb`, `remove_from_rss.rb`, `optimize_images.rb`)
- `_sass/`: SCSS source files
- `css/`: Compiled and minified CSS assets committed to the repo
- `js/`: Client-side scripts (`theme-switch.js`, `wp-dotcom-isso-scripts.js`, and minified outputs)
- `test/`: Front-matter linter, CSS freshness check, Minitest site contract suite, and HTML-Proofer runner
- `uploads/`, `images/`, `fonts/`, `static/`: Static media, web fonts, and standalone static files

## Local Development

### 1) Prerequisites

- Ruby (3.3+)
- Bundler
- Node.js (optional, only needed to run Stylelint locally)

### 2) Install dependencies

```bash
bundle install
```

### 3) Run the site locally

```bash
bundle exec jekyll serve --livereload
```

Open `http://127.0.0.1:4000`.

### 4) Build and run the test suite

```bash
bundle exec ruby test/lint_frontmatter.rb
bundle exec ruby test/check_assets.rb
JEKYLL_ENV=production bundle exec jekyll build
bundle exec ruby test/site_test.rb
bundle exec ruby test/run_htmlproofer.rb
```

Optional SCSS and JS lint checks:

```bash
npx stylelint "_sass/**/*.scss" --custom-syntax postcss-scss
node --check js/theme-switch.js js/wp-dotcom-isso-scripts.js js/wp-dotcom-scripts.js
```

Generated output goes to `_site/` unless overridden with `--destination` or `SITE_DIR`.

## CI/CD Workflows

- `.gitea/workflows/deploy.yml`: Runs on pushes to `main` and manual `workflow_dispatch` (`staging` or `production`). Runs `lint` (Stylelint, JS syntax, JSON validation), then `build-and-deploy` (Ruby syntax, front-matter, CSS freshness, production Jekyll build, `test/site_test.rb`, `html-proofer`), then `rsync` to the VPS.
- `.gitea/workflows/code-quality.yml`: Runs `lint` and `build-and-test` on pull requests and non-`main` branches without deploying.
- `.gitea/workflows/scheduled-audit.yml`: Weekly Sunday job checking external links (`html-proofer --external`) and outdated direct gems (`bundle outdated --only-explicit`).
- `.github/workflows/code-quality.yml`: Runs the same lint and build/test checks on GitHub pushes and pull requests.

## Content Workflow

### Blog posts

- Add Markdown files to `blog/_posts/` using `YYYY-MM-DD-title.md` naming.
- Include required front matter (`layout`, `title`, `date`) along with optional `tags`, `comments`, `location`, and `meta-description`.

### Projects

- Add collection documents to `_projects/`.
- Set `published: true` along with `layout`, `title`, `short`, and `date` when ready to publish.

## Styling, Scripts, and Plugins

- **Stylesheets**: Edit SCSS in `_sass/` (entrypoints: `_sass/screen.scss` and `_sass/isso.scss`; theme tokens in `_sass/_themes.scss`). Modules use Dart Sass `@use` and `sass:color` / `sass:math` / `sass:list`, and feature checks use native CSS `@supports`. Recompile `css/*.css` and `css/*.min.css` before committing, as `test/check_assets.rb` fails if compiled CSS is out of sync. Stylelint rules are in `.stylelintrc.json`.
- **Theme switcher**: `js/theme-switch.js` (minified to `js/theme-switch.min.js`) sets `data-theme` on `<html>`, persists choice in `localStorage`, and updates `aria-pressed` on the footer buttons (`#s`, `#d`, `#l`). It loads externally in `<head>` with an SRI hash and `data-cfasync="false"` so it remains CSP-safe and bypasses Cloudflare Rocket Loader.
- **Image optimization (`_plugins/optimize_images.rb`)**: Post-render hook that adds `loading="lazy"`, `decoding="async"`, and intrinsic `width`/`height` attributes to local images, and wraps `<img>` in `<picture>` with `<source>` tags if sibling `.avif` or `.webp` files exist on disk.
- **SRI (`_plugins/sri.rb`)**: Liquid filters (`sha512`, `sha384`, `sha256`, `sha1`, and `*text` variants) for integrity hashes and content IDs.
- **RSS filtering (`_plugins/remove_from_rss.rb`)**: Strips `.hide-from-rss` blocks from `feed.xml`.
- **Head metadata (`_includes/head.html`)**: Emits `<link rel="canonical">`, OpenGraph (`og:title`, `og:description`, `og:type`, `og:url`, `og:site_name`, `og:locale`, and optional `article:published_time` / `og:image`), SRI-verified stylesheets and scripts, feed discovery links, and Speculation Rules.

## Server and Deployment Notes

Deployment syncs `_site/` to the VPS over SSH (`rsync` in `.gitea/workflows/deploy.yml`). If configuring or updating Nginx on the host:

- **Asset caching**: Assets in `/css/*.min.css?v=...` and `/js/*.min.js?v=...` are cache-busted with the build timestamp (`site.time`), and `/fonts/` are static WOFF2/font files. Serve these with long cache lifetimes (for example `Cache-Control: public, max-age=31536000, immutable`).
- **Security headers**: Set `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, and a `Content-Security-Policy` matching your script/style/connect sources.
- **Cloudflare beacon console notice**: If Cloudflare Proxy has Web Analytics enabled, Cloudflare injects `https://static.cloudflareinsights.com/beacon.min.js` at the edge. Because this site uses self-hosted Fathom Analytics (`_includes/analytics-fathom.html`), blocking `static.cloudflareinsights.com` in CSP is harmless; to silence the console message, either disable Cloudflare Web Analytics in the Cloudflare dashboard or add `https://static.cloudflareinsights.com` to `script-src`.

If adapting this repository for another host, update `url`, `baseurl`, and `keep_files` in `_config.yml`.

## License

Copyright (c) 2015-2026 Will Presley.

