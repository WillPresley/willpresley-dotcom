# frozen_string_literal: true

require "date"
require "digest"
require "json"
require "minitest/autorun"
require "nokogiri"
require "rexml/document"
require "yaml"

class SiteOutputTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  SITE_DIR = File.expand_path(ENV.fetch("SITE_DIR", File.join(ROOT, "_site")))

  def site_path(rel)
    File.join(SITE_DIR, rel)
  end

  def test_critical_routes_exist
    expected = %w[
      index.html
      about/index.html
      uses/index.html
      blog/index.html
      blog/archive/index.html
      projects/index.html
      projects/ev_ou-cas/index.html
      projects/integratedservice/index.html
      static/music/full-export.html
      404/index.html
      robots.txt
      sitemap.xml
      feed.xml
      feed.json
      css/screen.min.css
      css/isso.min.css
    ]

    expected.each do |rel|
      assert File.exist?(site_path(rel)), "Expected built file missing: #{rel}"
    end
  end

  def test_tag_archives_render_posts
    tags = Dir.glob(File.join(ROOT, "blog/_posts/*.md")).flat_map do |post|
      match = File.read(post, encoding: "UTF-8").match(/\A---\s*\r?\n(.*?)\r?\n---/m)
      next [] unless match

      data = YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: true) || {}
      Array(data["tags"])
    end.uniq

    refute_empty tags, "Expected at least one blog tag"

    tags.each do |tag|
      tag_file = site_path("blog/tag/#{tag}/index.html")
      assert File.exist?(tag_file), "Missing tag archive page for '#{tag}'"

      doc = Nokogiri::HTML(File.read(tag_file, encoding: "UTF-8"))
      items = doc.css(".list-group-link-item")
      refute_empty items, "Tag archive page '#{tag}' rendered no posts"
    end
  end

  def test_no_leaked_source_or_workspace_files
    forbidden = %w[
      WillPresley-dotcom_vscode.code-workspace
      Gemfile
      Gemfile.lock
      node_modules
      _plugins
      _sass
      _sitedev
      test
    ]

    forbidden.each do |rel|
      refute File.exist?(site_path(rel)), "Forbidden source/dev artifact leaked into _site: #{rel}"
    end
  end

  def test_no_unrendered_liquid_tags
    html_files = Dir.glob(site_path("**/*.html")).reject do |path|
      path.include?("/static/")
    end

    html_files.each do |path|
      doc = Nokogiri::HTML(File.read(path, encoding: "UTF-8"))
      doc.css("pre, code, script, style").remove
      text = doc.text
      rel = path.sub("#{SITE_DIR}/", "")
      refute_match(/\{\{|\{%/, text, "Possible unrendered Liquid tag found in #{rel}")
    end
  end

  def test_rss_feed_contract
    xml_raw = File.read(site_path("feed.xml"), encoding: "UTF-8")
    doc = REXML::Document.new(xml_raw)
    items = doc.get_elements("//channel/item")
    refute_empty items, "feed.xml should contain RSS <item> elements"
    refute_includes xml_raw, "Jump Ahead", "remove_from_rss filter did not strip .hide-from-rss blocks"
  end

  def test_json_feed_contract
    feed = JSON.parse(File.read(site_path("feed.json"), encoding: "UTF-8"))
    assert_equal "https://jsonfeed.org/version/1.1", feed["version"]
    assert_kind_of Array, feed["items"]
    refute_empty feed["items"], "feed.json should contain items"

    feed["items"].each_with_index do |item, idx|
      %w[id title url date_published].each do |field|
        refute_nil item[field], "feed.json item[#{idx}] missing #{field}"
        refute_empty item[field].to_s, "feed.json item[#{idx}] empty #{field}"
      end
    end
  end

  def test_sitemap_contract
    doc = REXML::Document.new(File.read(site_path("sitemap.xml"), encoding: "UTF-8"))
    locs = doc.get_elements("//urlset/url/loc").map(&:text)
    assert_includes locs, "https://willpresley.com/"
    assert_includes locs, "https://willpresley.com/projects/"
    assert_includes locs, "https://willpresley.com/projects/ev_ou-cas/"
    refute_includes locs, "https://willpresley.com/feed.xml"
    refute_includes locs, "https://willpresley.com/feed.json"
    refute_includes locs, "https://willpresley.com/404/"
  end

  def test_sri_hashes_and_theme_switcher
    expected_screen_sri = "sha512-#{Digest::SHA512.base64digest(File.binread(site_path('css/screen.min.css')))}"
    expected_isso_sri = "sha512-#{Digest::SHA512.base64digest(File.binread(site_path('css/isso.min.css')))}"
    expected_theme_js_sri = "sha512-#{Digest::SHA512.base64digest(File.binread(site_path('js/theme-switch.min.js')))}"

    home_html = File.read(site_path("index.html"), encoding: "UTF-8")
    home_doc = Nokogiri::HTML(home_html)

    screen_link = home_doc.at_css('link[rel="stylesheet"][href*="screen.min.css"]')
    refute_nil screen_link, "Missing screen.min.css stylesheet link on home page"
    assert_equal expected_screen_sri, screen_link["integrity"], "screen.min.css SRI hash mismatch"

    theme_script = home_doc.at_css('head script[src*="/js/theme-switch.min.js"]')
    refute_nil theme_script, "Missing external theme-switch.min.js script in <head>"
    assert_equal "false", theme_script["data-cfasync"], "theme-switch.min.js should opt out of Cloudflare Rocket Loader"
    assert_equal expected_theme_js_sri, theme_script["integrity"], "theme-switch.min.js SRI hash mismatch"

    theme_js_src = File.read(site_path("js/theme-switch.min.js"), encoding: "UTF-8")
    assert_includes theme_js_src, "document.documentElement.dataset.theme"
    assert_includes theme_js_src, "aria-pressed"
    refute_includes theme_js_src, "document.body.id"

    screen_css = File.read(site_path("css/screen.min.css"), encoding: "UTF-8")
    assert_match(/\[aria-pressed=["']?true["']?\]/, screen_css, "Missing active aria-pressed styling for theme switcher")
    assert_match(/@supports\s*\(font-variant-ligatures:\s*common-ligatures\)/, screen_css)
    assert_includes screen_css, ".credits a:not(.back-to-top)", "Credits hover rule must exclude .back-to-top"

    home_doc.css("a.comments-link").each do |link|
      refute_empty link.text.strip, "comments-link should have accessible fallback text"
      refute_empty link["aria-label"].to_s.strip, "comments-link should have aria-label"
    end

    inline_scripts = home_doc.css("script:not([src])").reject { |s| s["type"] == "speculationrules" }.map(&:text).join("\n")
    refute_includes inline_scripts, "dataset.theme", "Theme switching should live in external theme-switch.min.js (CSP safe)"
    refute_includes inline_scripts, "document.body.id"

    refute_includes home_doc.at_css("html")["class"].to_s, "no-js", "Modernizr no-js class should be removed"
    assert_nil home_doc.at_css('script[src*="wp-dotcom-scripts-combined"]'), "Modernizr bundle should not be loaded"
    assert_nil home_doc.at_css('script[src*="modernizr"]'), "Modernizr should not be loaded"

    %w[s d l].each do |id|
      refute_nil home_doc.at_css("footer button##{id}[type='button']"), "Missing footer theme switcher button ##{id}"
    end

    refute_nil home_doc.at_css(".site#top"), "Missing #top anchor target on .site wrapper"
    assert_nil home_doc.at_css('a[name="top"]'), "Deprecated <a name=\"top\"> anchor should be removed"

    post_doc = Nokogiri::HTML(File.read(site_path("blog/taking-back-the-scroll-wheel/index.html"), encoding: "UTF-8"))
    isso_link = post_doc.at_css('link[rel="stylesheet"][href*="isso.min.css"]')
    refute_nil isso_link, "Missing isso.min.css link on comment-enabled post"
    assert_equal expected_isso_sri, isso_link["integrity"], "isso.min.css SRI hash mismatch"
  end

  def test_html_seo_basics
    html_files = Dir.glob(site_path("**/*.html")).reject do |path|
      path.include?("/static/")
    end

    html_files.each do |path|
      rel = path.sub("#{SITE_DIR}/", "")
      doc = Nokogiri::HTML(File.read(path, encoding: "UTF-8"))
      html_el = doc.at_css("html")
      refute_nil html_el, "Missing <html> element in #{rel}"
      refute_empty html_el["lang"].to_s, "Missing html[lang] in #{rel}"

      title_el = doc.at_css("head title")
      refute_nil title_el, "Missing <title> in #{rel}"
      refute_empty title_el.text.strip, "Empty <title> in #{rel}"

      desc_el = doc.at_css('head meta[name="description"]')
      refute_nil desc_el, "Missing meta[name=description] in #{rel}"
      refute_empty desc_el["content"].to_s.strip, "Empty meta[name=description] in #{rel}"

      built_el = doc.at_css('head meta[name="build-timestamp"]')
      refute_nil built_el, "Missing meta[name=build-timestamp] in #{rel}"
      assert_match(/\ABuilt: \d{4}-\d{2}-\d{2}_\d{2}-\d{2}(?:am|pm)\z/, built_el["content"].to_s)

      canonical_el = doc.at_css('head link[rel="canonical"]')
      refute_nil canonical_el, "Missing link[rel=canonical] in #{rel}"
      assert_match(%r{\Ahttps://willpresley\.com/}, canonical_el["href"].to_s)

      %w[og:title og:description og:type og:url].each do |prop|
        og_el = doc.at_css("head meta[property=\"#{prop}\"]")
        refute_nil og_el, "Missing meta[property=#{prop}] in #{rel}"
        refute_empty og_el["content"].to_s.strip, "Empty meta[property=#{prop}] in #{rel}"
      end
    end
  end

  def test_post_images_optimized
    london_doc = Nokogiri::HTML(File.read(site_path("blog/our-trip-to-london-2019/index.html"), encoding: "UTF-8"))
    imgs = london_doc.css("main img")
    refute_empty imgs, "Expected images in London 2019 post"

    imgs.each do |img|
      assert_equal "lazy", img["loading"], "Expected loading=lazy on #{img['src']}"
      assert_equal "async", img["decoding"], "Expected decoding=async on #{img['src']}"
      refute_empty img["width"].to_s, "Expected width attribute on #{img['src']}"
      refute_empty img["height"].to_s, "Expected height attribute on #{img['src']}"
    end
  end
end
