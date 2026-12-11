#!/usr/bin/env ruby
# frozen_string_literal: true

require "html-proofer"

site_dir = File.expand_path(ENV.fetch("SITE_DIR", File.expand_path("../_site", __dir__)))
check_external = ARGV.include?("--external")

options = {
  assume_extension: true,
  allow_hash_href: true,
  disable_external: !check_external,
  ignore_files: [
    %r{static/music/}
  ],
  # Normalize production absolute URLs back to local _site/ paths for internal verification
  swap_urls: {
    %r{\Ahttps?://willpresley\.com} => ""
  },
  # Ignore third-party embed/CDN endpoints and bot-blocking profile URLs
  ignore_urls: [
    %r{\Ahttps://comments\.willpresley\.com/},
    %r{\Ahttps://cdn\.usefathom\.com/},
    %r{\Ahttps?://(?:www\.)?linkedin\.com/in/willpresley/?\z}
  ],
  # Enforce alt attributes on images and validate internal links/scripts
  checks: %w[Links Scripts Images],
  enforce_https: false,
  ignore_status_codes: [403],
  hydra: {
    max_concurrency: 10
  },
  typhoeus: {
    timeout: 30,
    connecttimeout: 15,
    accept_encoding: ""
  }
}

proofer = HTMLProofer.check_directory(site_dir, options)

# Prevent html-proofer 5.2.3 from raising ArgumentError on response.body.delete!("\x00")
# when external servers return binary or malformed UTF-8 payloads.
proofer.before_request do |request|
  request.on_complete do |response|
    if response.body && !response.body.valid_encoding?
      response.body.scrub!("")
    end
  end
end

proofer.run
