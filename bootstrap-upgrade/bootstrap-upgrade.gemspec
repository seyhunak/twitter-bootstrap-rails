require_relative "lib/bootstrap_upgrade/version"

Gem::Specification.new do |s|
  s.name        = "bootstrap-upgrade"
  s.version     = BootstrapUpgrade::VERSION
  s.authors     = ["Seyhun Akyurek"]
  s.email       = ["seyhunak@gmail.com"]
  s.license     = 'MIT'
  s.homepage    = "https://github.com/seyhunak/twitter-bootstrap-rails/tree/main/bootstrap-upgrade"
  s.summary     = "Finds the Bootstrap code to change when upgrading to Bootstrap 5 or 6"
  s.description = "Scans ERB, Haml, Slim, HTML and Ruby helpers for markup from older Bootstrap versions and lists each replacement with its file and line. Needs neither Rails nor the app's bundle, and never edits files."

  # Apps still on Bootstrap 3 or 4 are often on an old Ruby too.
  s.required_ruby_version = '>= 2.6'

  s.metadata = {
    "source_code_uri" => s.homepage,
    "changelog_uri" => "https://github.com/seyhunak/twitter-bootstrap-rails/blob/main/bootstrap-upgrade/CHANGELOG.md",
    "bug_tracker_uri" => "https://github.com/seyhunak/twitter-bootstrap-rails/issues",
    "rubygems_mfa_required" => "true"
  }

  s.files = Dir.chdir(__dir__) { Dir["lib/**/*", "exe/*"].select { |f| File.file?(f) } + %w[README.md CHANGELOG.md LICENSE] }
  s.bindir        = "exe"
  s.executables   = ["bootstrap-upgrade"]
  s.require_paths = ["lib"]
end
