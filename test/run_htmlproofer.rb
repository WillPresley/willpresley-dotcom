#!/usr/bin/env ruby
# frozen_string_literal: true

require "html-proofer"

site_dir = File.expand_path(ENV.fetch("SITE_DIR", File.expand_path("../_site", __dir__)))
check_external = ARGV.include?("--external")

options = {
  assume_extension: true,
  allow_hash_href: true,
  allow_missing_href: true,
  disable_external: !check_external,
  ignore_files: [
    %r{static/music/}
  ],
  # Normalize production absolute URLs back to local _site/ paths for internal verification
  swap_urls: {
    %r{\Ahttps?://willpresley\.com} => ""
  },
  # Ignore third-party embed/CDN endpoints and mailto/tel links
  ignore_urls: [
    %r{\Ahttps://comments\.willpresley\.com/},
    %r{\Ahttps://cdn\.usefathom\.com/}
  ],
  # Do not fail on missing alt tags in older blog posts, though report other HTML/link errors
  checks: %w[Links Scripts Images],
  enforce_https: false,
  typhoeus: {
    timeout: 15,
    connecttimeout: 10
  }
}

HTMLProofer.check_directory(site_dir, options).run
