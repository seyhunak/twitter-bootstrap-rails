source "https://rubygems.org"

# Specify your gem's dependencies in twitter-bootstrap-rails.gemspec
gemspec
gem 'bootstrap-upgrade', :path => 'bootstrap-upgrade'

# Develop and test against the patched Rails: 8.1.4.1 fixes 21 security issues.
# Gemfile.lock is gitignored, so this is what keeps contributors on it.
# CI sets RAILS_VERSION (e.g. "8.0") to run the suite against other Rails lines.
if (rails_version = ENV['RAILS_VERSION'])
  gem 'railties', "~> #{rails_version}.0"
  gem 'actionpack', "~> #{rails_version}.0"
else
  gem 'railties', '~> 8.1.4', '>= 8.1.4.1'
  gem 'actionpack', '~> 8.1.4', '>= 8.1.4.1'
end

group :development, :test do
  gem 'rb-readline'
  gem 'guard'
  gem 'guard-rspec'
  gem 'pry'
end
group :test do
  gem 'rake'
  gem 'rspec'
  gem 'rspec-html-matchers'
  gem 'rspec-activemodel-mocks'
end
