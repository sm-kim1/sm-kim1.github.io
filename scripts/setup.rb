#!/usr/bin/env ruby
# frozen_string_literal: true

# Cross-platform workspace setup script for Orca (Windows PowerShell/cmd, macOS, Linux).
# Configures Bundler to install gems into the local vendor/bundle directory without
# modifying Gemfile.lock, and skips installation when dependencies are already satisfied.

repo_root = File.expand_path("..", __dir__)
Dir.chdir(repo_root)

def run_bundle(*args)
  system("bundle", *args)
end

unless run_bundle("config", "set", "--local", "path", "vendor/bundle")
  warn "Failed to configure Bundler local path (vendor/bundle)."
  exit 1
end

if run_bundle("check")
  puts "Ruby dependencies are already installed in vendor/bundle."
  exit 0
end

puts "Installing Ruby dependencies into vendor/bundle..."
unless run_bundle("install")
  warn "bundle install failed."
  exit 1
end

puts "Workspace setup complete."
