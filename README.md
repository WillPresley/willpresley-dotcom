# willpresley-dotcom

Source code for [https://willpresley.com](https://willpresley.com), a static personal site built with Jekyll.

## Overview

This repository contains:

- A blog with Markdown posts and tag pages
- A projects collection with custom permalinks/navigation
- Custom Jekyll plugins for sitemap generation, tags, and collection behavior
- SCSS source files with minified CSS output committed to the repo
- Client-side theme switching (system/dark/light)
- RSS (`feed.xml`) and JSON Feed (`feed.json`)
- Isso comments integration

## Tech Stack

- Ruby + Jekyll
- Liquid templates (`_layouts`, `_includes`)
- SCSS (`_sass`) compiled to `css/*.min.css`
- Vanilla JavaScript (`js/`)
- Custom Ruby plugins in `_plugins/`

Primary config lives in `_config.yml`.

## Repository Layout

- `_config.yml`: Site metadata, collections, plugin config, sitemap config
- `index.html`, `about.md`, `blog.md`, `uses.md`: Top-level pages
- `blog/_posts/`: Blog post source files
- `_projects/`: Project collection entries
- `_layouts/`: Page/post/project templates
- `_includes/`: Shared partials (head, nav, analytics, comments, etc.)
- `_plugins/`: Custom Jekyll plugin code
- `_sass/`: SCSS source
- `css/`: Compiled/minified CSS assets
- `js/`: Front-end scripts (theme switch and site scripts)
- `uploads/`, `images/`, `fonts/`, `static/`: Static assets

## Local Development

### 1) Prerequisites

- Ruby (3.3+)
- Bundler

### 2) Install dependencies

```bash
bundle install
```

### 3) Run the site locally

From the repository root:

```bash
bundle exec jekyll serve --livereload
```

Then open `http://127.0.0.1:4000`.

### 4) Production build & test suite (local check)

```bash
JEKYLL_ENV=production bundle exec jekyll build
bundle exec ruby test/lint_frontmatter.rb
bundle exec ruby test/check_assets.rb
bundle exec ruby test/site_test.rb
bundle exec ruby test/run_htmlproofer.rb
```

Generated output goes to `_site/` unless overridden.

## CI/CD Workflows

- `.gitea/workflows/deploy.yml`: Runs on pushes to `main` and manual `workflow_dispatch` (`staging` or `production`). Strictly gated: `lint` (Stylelint, JS, JSON) → `build-and-deploy` (Ruby syntax, front-matter, CSS freshness, Jekyll build, `test/site_test.rb`, `html-proofer`) → `rsync` to VPS.
- `.gitea/workflows/code-quality.yml`: Runs `lint` and `build-and-test` on pull requests and non-`main` branches without deploying.
- `.gitea/workflows/scheduled-audit.yml`: Weekly Sunday audit checking external links (`html-proofer --external`) and outdated direct gems (`bundle outdated --only-explicit`).

## Content Workflow

### Blog posts

- Add Markdown files to `blog/_posts/` using `YYYY-MM-DD-title.md` naming.
- Set front matter fields like `layout`, `title`, `date`, `tags`, and `comments` as needed.

### Projects

- Add new collection documents to `_projects/`.
- Collection pages use Jekyll's native `projects` collection (`/projects/:name/`), with the index page at `projects.md`.

## Styling and Scripts

- Edit SCSS in `_sass/` (entrypoint: `_sass/screen.scss`, theme CSS custom properties in `_sass/_themes.scss`).
- Compiled assets are committed under `css/`.
- Theme toggle behavior (System / Dark / Light) uses CSS custom properties with `data-theme` on `<html>` (`_includes/head.html`, `_layouts/default.html`, and `js/theme-switch.js`).
- Style lint config is in `.stylelintrc.json`.

## Notable Customizations

- `jekyll-archives`: Generates per-tag blog index pages (`/blog/tag/:name/`)
- `jekyll-sitemap`: Generates `sitemap.xml`
- `_plugins/sri.rb`: Supports Subresource Integrity hashing (`sha512`, etc.) and `sha1text` IDs in templates
- `_plugins/remove_from_rss.rb`: Strips `.hide-from-rss` blocks from RSS output (`feed.xml`)

## Current Repository Snapshot

- Blog posts: 15
- Project entries: 3
- Custom plugin files: 7
- Latest post file: `2026-05-22-taking-back-the-scroll-wheel.md`

## Deployment Notes

Deployment in this repo appears to rely on an external/private build script and server-specific paths.
If you are adapting this project for a different host, review:

- `_config.yml` (`source`, `url`, `baseurl`, sitemap settings)
- Asset URL usage in `_includes/head.html` and `_layouts/default.html`

## License

Copyright (c) 2015-2026 Will Presley.
