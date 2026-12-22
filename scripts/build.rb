#!/usr/bin/env ruby
# frozen_string_literal: true

# Check and build Minecraft data pack release zips.
#
#   ruby scripts/build.rb check [--tag TAG] [--root DIR]
#   ruby scripts/build.rb build [--out DIR] [--root DIR]
#   ruby scripts/build.rb tag   [--root DIR]
#   ruby scripts/build.rb notes [--root DIR]
#
# release.json holds the pack version, Minecraft target, pack.mcmeta keys, variants and Modrinth settings.
# scripts/pack.yml holds the zip include list and the folder-name rules.

gemfile = File.expand_path("../Gemfile", __dir__)
ENV["BUNDLE_GEMFILE"] ||= gemfile if File.file?(gemfile)
require "bundler/setup"
require "fileutils"
require "json"
require "optparse"
require "pathname"
require "yaml"
require "zip"

PACK = YAML.load_file(File.expand_path("pack.yml", __dir__))
SEMVER = /\A\d+\.\d+\.\d+\z/
MODRINTH_ID = /\A[A-Za-z0-9]{8}\z/
VARIANT_NAME = /\A[a-z0-9]+(-[a-z0-9]+)*\z/
DISABLE = /datapack\s+disable\s+"file\/([^"]+)"/

class Report
  attr_reader :errors
  def initialize = @errors = []
  def err(msg) = (@errors << msg; puts "ERROR: #{msg}")
  def ok? = @errors.empty?
end

def zip_name(manifest, variant = nil)
  "#{manifest['name']}#{variant ? "-#{variant}" : ""}-mc#{manifest['minecraft']}.zip"
end

def expected_tag(manifest)
  "v#{manifest['version']}-mc#{manifest['minecraft']}"
end

def format_of(manifest)
  value = manifest.dig("mcmeta", "min_format") || manifest.dig("mcmeta", "pack_format")
  value.is_a?(Array) ? value[0] : value
end

def load_json(path, label, rep)
  JSON.parse(path.read(encoding: "UTF-8"))
rescue Errno::ENOENT
  rep.err("missing #{label}")
  nil
rescue JSON::ParserError => e
  rep.err("#{label}: invalid JSON: #{e.message}")
  nil
end

def load_manifest(root, rep)
  manifest = load_json(root.join("release.json"), "release.json", rep)
  return nil unless manifest
  %w[name version minecraft mcmeta].each { |key| rep.err("release.json is missing '#{key}'") unless manifest.key?(key) }
  return nil unless rep.ok?
  rep.err("version '#{manifest['version']}' is not MAJOR.MINOR.PATCH") unless SEMVER.match?(manifest["version"].to_s)
  (manifest["variants"] || {}).each do |name, spec|
    rep.err("variant '#{name}' must be lowercase letters, digits and dashes") unless VARIANT_NAME.match?(name)
    dir = spec.is_a?(Hash) ? spec["dir"] : nil
    rep.err("variant '#{name}': directory #{dir.inspect} not found") if dir.nil? || !root.join(dir).directory?
  end
  check_modrinth(manifest, rep)
  manifest
end

def check_modrinth(manifest, rep)
  mr = manifest["modrinth"]
  return if mr.nil?
  return rep.err("release.json: 'modrinth' must be an object") unless mr.is_a?(Hash)
  rep.err("release.json: modrinth.project_id must be the 8 character project ID (not the slug)") unless MODRINTH_ID.match?(mr["project_id"].to_s)
  versions = mr.fetch("game_versions", [manifest["minecraft"]])
  unless versions.is_a?(Array) && versions.any? && versions.all?(String)
    rep.err("release.json: modrinth.game_versions must be a non-empty list of strings")
  elseif !versions.include?(manifest["minecraft"])
    rep.err("release.json: modrinth.game_versions must include '#{manifest['minecraft']}'")
  end
  rep.err("release.json: modrinth.variants must be 'files' or 'versions'") unless %w[files versions].include?(mr.fetch("variants", "files"))
  rep.err("release.json: modrinth.version_type must be release, beta or alpha") unless %w[release beta alpha].include?(mr.fetch("version_type", "release"))
end

def add_tree(files, dir, prefix_root)
  dir.find do |path|
    next unless path.file?
    next if path.basename.to_s.start_with?(".")
    files[path.relative_path_from(prefix_root).to_s.tr("\\", "/")] = path
  end
end

def collect(root, manifest, variant = nil)
  files = {}
  PACK.fetch("include").each do |entry|
    path = root.join(entry)
    files[entry] = path if path.file?
    add_tree(files, path, root) if path.directory?
  end
  add_tree(files, root.join(manifest["variants"][variant]["dir"]), root.join(manifest["variants"][variant]["dir"])) if variant
  files
end

def mcmeta_bytes(files, manifest, variant, rep, label)
  return rep.err("#{label}: pack.mcmeta is missing") unless files["pack.mcmeta"]
  doc = load_json(files["pack.mcmeta"], "#{label}: pack.mcmeta", rep)
  return nil unless doc
  pack = doc["pack"] || {}
  rep.err("#{label}: pack.mcmeta has no pack.description") unless pack.key?("description")
  manifest["mcmeta"].each do |key, value|
    rep.err("#{label}: pack.mcmeta pack.#{key} is #{pack[key].inspect}, release.json says #{value.inspect}") if pack[key] != value
  end
  suffix = variant ? manifest.dig("variants", variant, "description_suffix").to_s : ""
  pack["description"] += suffix if !suffix.empty? && pack["description"].is_a?(String)
  "#{JSON.pretty_generate(doc)}\n"
end

def check_files(files, manifest, variant, rep)
  label = variant ? "variant '#{variant}'" : "base"
  expected_zip = zip_name(manifest, variant)
  mcmeta_bytes(files, manifest, variant, rep, label)

  data_files = files.select { |key, _| key.start_with?("data/") }
  return rep.err("#{label}: no files under data/") if data_files.empty?

  data_files.each { |key, path| load_json(path, "#{label}: #{key}", rep) if key.end_with?(".json", ".mcmeta") }

  fmt = format_of(manifest)
  singular = fmt >= PACK.fetch("singular_format")
  seen = {}
  data_files.each_key do |key|
    parts = key.split("/")
    next if parts.length < 4
    inner = parts[2..].join("/")
    PACK.fetch("folders").each do |old, new|
      wrong, right = singular ? [old, new] : [new, old]
      next unless inner == wrong || inner.start_with?("#{wrong}/")
      next if seen[[parts[1], wrong]]
      seen[[parts[1], wrong]] = true
      rep.err("#{label}: data/#{parts[1]}/#{wrong}: pack format #{fmt} expects '#{right}'")
    end
  end

  func_dir = singular ? "function" : "functions"
  data_files.each do |key, path|
    parts = key.split("/")
    next unless parts.length == 6 && parts[2, 2] == ["tags", func_dir] && key.end_with?(".json")
    doc = load_json(path, "#{label}: #{key}", rep) || {}
    (doc["values"] || []).each do |entry|
      value = entry.is_a?(Hash) ? entry["id"] : entry
      next if value.to_s.start_with?("#")
      ns, fpath = value.to_s.split(":", 2)
      target = "data/#{ns}/#{func_dir}/#{fpath}.mcfunction"
      rep.err("#{label}: #{key} lists '#{value}' but #{target} does not exist") unless files.key?(target)
    end
  end

  data_files.each do |key, path|
    next unless key.end_with?(".mcfunction")
    path.read(encoding: "UTF-8").each_line.with_index(1) do |line, lineno|
      rep.err("#{label}: #{key}:#{lineno}: command starts with '/' (not allowed in functions)") if line.lstrip.start_with?("/")
      match = DISABLE.match(line)
      if match && match[1] != expected_zip
        rep.err("#{label}: #{key}:#{lineno}: 'datapack disable' names '#{match[1]}' but this release zip is '#{expected_zip}'")
      end
    end
  end
end

def check(root, tag = nil)
  rep = Report.new
  manifest = load_manifest(root, rep)
  return [rep, nil] unless manifest
  rep.err("tag '#{tag}' does not match release.json (expected '#{expected_tag(manifest)}')") if tag && tag != expected_tag(manifest)
  ([nil] + (manifest["variants"] || {}).keys).each { |variant| check_files(collect(root, manifest, variant), manifest, variant, rep) }
  [rep, manifest]
end

def write_zip(target, entries)
  FileUtils.rm_f(target)
  Zip::OutputStream.open(target.to_s, suppress_extra_fields: true) do |zip|
    entries.each do |name, data|
      entry = Zip::Entry.new(nil, name, time: Time.utc(1980, 1, 1))
      entry.fstype = Zip::FSTYPE_UNIX
      entry.unix_perms = 0o644
      zip.put_next_entry(entry)
      zip.write(data)
    end
  end
end

def build(root, out_dir)
  rep, manifest = check(root)
  unless rep.ok?
    puts "#{rep.errors.length} problem(s); not building."
    return 1
  end
  out_dir = Pathname.new(out_dir)
  FileUtils.mkdir_p(out_dir)
  ([nil] + (manifest["variants"] || {}).keys).each do |variant|
    files = collect(root, manifest, variant)
    mcmeta = mcmeta_bytes(files, manifest, variant, Report.new, variant || "base")
    target = out_dir.join(zip_name(manifest, variant))
    entries = files.keys.sort.map { |key| [key, key == "pack.mcmeta" ? mcmeta : files[key].binread] }
    write_zip(target, entries)
    puts "built #{target} (#{files.length} files)"
  end
  0
end

def changelog_section(root, manifest)
  changelog = root.join("CHANGELOG.md")
  return "Release #{manifest['version']} for Minecraft #{manifest['minecraft']}" unless changelog.file?
  text = changelog.read(encoding: "UTF-8")
  start = text.match(/^##\s+\[?v?#{Regexp.escape(manifest['version'])}\]?.*?$/)
  return nil unless start
  rest = text[start.end(0)..]
  nxt = rest.match(/^##\s/)
  (nxt ? rest[0...nxt.begin(0)] : rest).strip
end

def notes(root)
  rep, manifest = check(root)
  return 1 unless manifest
  section = changelog_section(root, manifest)
  return (warn "ERROR: CHANGELOG.md has no '## #{manifest['version']}' section"; 1) unless section
  puts section
  0
end

cmd = ARGV.shift
abort "Usage: ruby scripts/build.rb check|build|tag|notes [--root DIR] [--tag TAG] [--out DIR]" unless %w[check build tag notes].include?(cmd)
options = { root: File.expand_path("..", __dir__), tag: nil, out: "dist" }
OptionParser.new do |opts|
  opts.on("--root DIR") { |v| options[:root] = v }
  opts.on("--tag TAG") { |v| options[:tag] = v }
  opts.on("--out DIR") { |v| options[:out] = v }
end.parse!
root = Pathname.new(options[:root]).expand_path

exit case cmd
when "check"
  rep, = check(root, options[:tag])
  puts(rep.ok? ? "OK" : "#{rep.errors.length} problem(s)")
  rep.ok? ? 0 : 1
when "build"
  build(root, options[:out])
when "tag"
  rep, manifest = check(root)
  abort unless manifest
  puts expected_tag(manifest)
  0
else
  notes(root)
end
