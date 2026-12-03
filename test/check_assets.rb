#!/usr/bin/env ruby
# frozen_string_literal: true

require "sass-embedded"

ROOT = File.expand_path("..", __dir__)
TARGETS = [
  ["_sass/screen.scss", "css/screen.min.css"],
  ["_sass/isso.scss", "css/isso.min.css"]
].freeze

stale = []

TARGETS.each do |src_rel, dst_rel|
  src = File.join(ROOT, src_rel)
  dst = File.join(ROOT, dst_rel)

  compiled = Sass.compile(
    src,
    style: :compressed,
    load_paths: [File.join(ROOT, "_sass")],
    silence_deprecations: %w[import global-builtin color-functions]
  ).css

  current = File.exist?(dst) ? File.read(dst, encoding: "UTF-8") : nil
  if current == compiled
    puts "CSS up-to-date: #{dst_rel} (#{compiled.bytesize} bytes)"
  else
    stale << "#{dst_rel} is out of sync with #{src_rel}"
  end
end

unless stale.empty?
  warn "Asset freshness check failed:"
  stale.each { |msg| warn "  - #{msg}" }
  warn "Recompile CSS from _sass/ before committing."
  exit 1
end
