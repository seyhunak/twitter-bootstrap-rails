#!/usr/bin/env rake
require 'bundler'
require 'rspec/core/rake_task'

# Adds `rake build`, `rake install` and `rake release`. `build` writes the gem
# to pkg/, which is gitignored.
Bundler::GemHelper.install_tasks

RSpec::Core::RakeTask.new(:spec) do |task|
  task.rspec_opts = ['--color', '--format', 'doc']
end

task :default => :spec
