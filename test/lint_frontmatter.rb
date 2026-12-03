#!/usr/bin/env ruby
# frozen_string_literal: true

require "date"
require "yaml"

ROOT = File.expand_path("..", __dir__)
errors = []

def extract_frontmatter(path)
  content = File.read(path, encoding: "UTF-8")
  match = content.match(/\A---\s*\r?\n(.*?)\r?\n---\s*(?:\r?\n|\z)/m)
  return nil unless match

  YAML.safe_load(match[1], permitted_classes: [Date, Time], aliases: true) || {}
end

post_files = Dir.glob(File.join(ROOT, "blog/_posts/*.md")).sort
project_files = Dir.glob(File.join(ROOT, "_projects/*.md")).sort
page_files = %w[404.md about.md blog.md index.html projects.md uses.md blog/archive.md]
             .map { |f| File.join(ROOT, f) }
             .select { |f| File.exist?(f) }

post_files.each do |path|
  rel = path.sub("#{ROOT}/", "")
  data = extract_frontmatter(path)
  if data.nil?
    errors << "#{rel}: missing YAML front matter"
    next
  end
  %w[layout title date].each do |key|
    errors << "#{rel}: missing '#{key}'" if data[key].nil? || data[key].to_s.strip.empty?
  end
rescue Psych::SyntaxError => e
  errors << "#{rel}: YAML syntax error (#{e.message})"
end

project_files.each do |path|
  rel = path.sub("#{ROOT}/", "")
  data = extract_frontmatter(path)
  if data.nil?
    errors << "#{rel}: missing YAML front matter"
    next
  end
  next unless data["published"]

  %w[layout title short date].each do |key|
    errors << "#{rel}: missing '#{key}'" if data[key].nil? || data[key].to_s.strip.empty?
  end
rescue Psych::SyntaxError => e
  errors << "#{rel}: YAML syntax error (#{e.message})"
end

page_files.each do |path|
  rel = path.sub("#{ROOT}/", "")
  data = extract_frontmatter(path)
  if data.nil?
    errors << "#{rel}: missing YAML front matter"
    next
  end
  errors << "#{rel}: missing 'layout'" if data["layout"].nil? || data["layout"].to_s.strip.empty?
rescue Psych::SyntaxError => e
  errors << "#{rel}: YAML syntax error (#{e.message})"
end

if errors.empty?
  puts "Front-matter OK (#{post_files.size} posts, #{project_files.size} projects, #{page_files.size} pages)"
else
  warn "Front-matter validation failed:"
  errors.each { |err| warn "  - #{err}" }
  exit 1
end
