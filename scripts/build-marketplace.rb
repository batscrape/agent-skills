# Builds .claude-plugin/marketplace.json and plugin.json from each skill's
# SKILL.md frontmatter, so the Claude Code catalogue never drifts from the
# skills themselves. Run from the repository root: ruby scripts/build-marketplace.rb
require "json"
require "yaml"

root = File.expand_path("..", __dir__)
version = "0.1.0"

plugins = Dir.glob(File.join(root, "skills", "*", "SKILL.md")).sort.map do |path|
  front = File.read(path)[/\A---\r?\n(.*?)\r?\n---\r?\n/m, 1] or abort("No frontmatter: #{path}")
  meta = YAML.safe_load(front)
  info = meta["metadata"] || {}
  # The catalogue shows one line: the description's first sentence.
  summary = meta["description"].to_s.strip.split(/(?<=\.)\s/).first
  # Each skill folder holds SKILL.md at its root and no plugin.json, so this
  # entry is the plugin's whole manifest; "skills": "./" loads that one skill.
  {
    "name" => meta["name"],
    "source" => "./skills/#{meta['name']}",
    "skills" => "./",
    "description" => summary,
    "author" => { "name" => "BatScrape" },
    "license" => meta["license"] || "Apache-2.0",
    "keywords" => info["keywords"].to_s.split(",").map(&:strip).reject(&:empty?),
    "category" => info["category"] || "data-extraction",
    "version" => info["version"] || version
  }
end
abort("No skills found under skills/") if plugins.empty?

owner = { "name" => "BatScrape", "email" => "info@batscrape.com", "url" => "https://batscrape.com" }
description = "Agent Skills that collect public web data with BatScrape's Apify Actors, " \
              "with cost estimates and run caps built in"

marketplace = {
  "name" => "batscrape-agent-skills",
  "owner" => owner,
  "description" => description,
  "version" => version,
  "plugins" => plugins
}
plugin = {
  "name" => "batscrape-agent-skills",
  "version" => version,
  "description" => description,
  "author" => owner,
  "homepage" => "https://github.com/batscrape/agent-skills",
  "repository" => "https://github.com/batscrape/agent-skills",
  "license" => "Apache-2.0",
  "keywords" => %w[apify scraping data-extraction social-media agent-skills]
}

dir = File.join(root, ".claude-plugin")
Dir.mkdir(dir) unless Dir.exist?(dir)
File.write(File.join(dir, "marketplace.json"), JSON.pretty_generate(marketplace) + "\n")
File.write(File.join(dir, "plugin.json"), JSON.pretty_generate(plugin) + "\n")
puts "Wrote #{plugins.size} plugins: #{plugins.map { |p| p['name'] }.join(', ')}"
