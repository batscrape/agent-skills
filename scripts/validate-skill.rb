# Validates one Agent Skills folder against the agentskills.io specification
# (frontmatter rules) plus local checks: links, body length, secrets, markers.
# Usage: ruby scripts/validate-skill.rb skills/<name>
require "yaml"
dir = ARGV[0] or abort("usage: ruby scripts/validate-skill.rb skills/<name>")
errors, notes = [], []
src = File.read(File.join(dir, "SKILL.md"))
m = src.match(/\A---\r?\n(.*?)\r?\n---\r?\n(.*)\z/m) or abort("FAIL: no YAML frontmatter")
fm = YAML.safe_load(m[1]); body = m[2]
allowed = %w[name description license compatibility metadata allowed-tools]
(fm.keys - allowed).each { |k| errors << "non-spec frontmatter field: #{k}" }
name = fm["name"].to_s
errors << "name must be 1-64 chars (#{name.length})" unless (1..64).cover?(name.length)
errors << "name has invalid characters or hyphens: #{name}" unless name.match?(/\A[a-z0-9]+(-[a-z0-9]+)*\z/)
errors << "name must equal folder (#{File.basename(File.expand_path(dir))})" unless name == File.basename(File.expand_path(dir))
errors << "name contains a reserved word" if name.match?(/claude|anthropic/)
desc = fm["description"].to_s
errors << "description must be 1-1024 chars (#{desc.length})" unless (1..1024).cover?(desc.length)
if fm.key?("compatibility")
  c = fm["compatibility"].to_s
  errors << "compatibility must be 1-500 chars (#{c.length})" unless (1..500).cover?(c.length)
end
if fm.key?("metadata")
  md = fm["metadata"]
  if md.is_a?(Hash)
    md.each { |k, v| errors << "metadata #{k} must be a string (is #{v.class})" unless k.is_a?(String) && v.is_a?(String) }
  else
    errors << "metadata must be a map"
  end
end
lines = body.lines.count
errors << "body is #{lines} lines (keep under 500)" if lines >= 500
Dir.glob(File.join(dir, "**/*.md")).each do |f|
  t = File.read(f)
  t.scan(/\]\(([^)#\s]+)\)/).flatten.reject { |l| l =~ /\A[a-z]+:/ }.each do |l|
    errors << "#{f.sub(dir + '/', '')}: broken link #{l}" unless File.exist?(File.join(File.dirname(f), l))
  end
  errors << "#{f.sub(dir + '/', '')}: secret-like string" if t.match?(/apify_api_[A-Za-z0-9]{20,}|ghp_[A-Za-z0-9]{20,}|sk-[A-Za-z0-9]{20,}/)
  errors << "#{f.sub(dir + '/', '')}: token in a URL" if t.match?(/[?&]token=/)
  errors << "#{f.sub(dir + '/', '')}: TBD/TODO marker" if t.match?(/\b(TBD|TODO|FIXME|REPLACE)\b/)
  refs = t.scan(/[?&]fpr=([A-Za-z0-9]+)/).flatten.uniq
  notes << "#{f.sub(dir + '/', '')}: referral codes #{refs.join(',')}" unless refs.empty?
end
notes << "name=#{name} (#{name.length}/64) description=#{desc.length}/1024 body=#{lines} lines"
notes << "files: " + Dir.glob(File.join(dir, "**/*")).select { |f| File.file?(f) }.map { |f| f.sub(dir + "/", "") }.sort.join(", ")
puts notes
puts(errors.empty? ? "PASS: no spec or local errors" : errors.map { |e| "FAIL: #{e}" })
exit(errors.empty? ? 0 : 1)
