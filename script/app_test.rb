# Tests the gem in a real Rails app: creates one with `rails new`, runs the
# generators in every asset mode and template engine, then loads the pages and
# submits the forms (app_test/probe.rb). Then it adds Devise and does the same
# for the bootstrap:devise views (app_test/devise_probe.rb). The specs only check
# generated text.
#
#   ruby script/app_test.rb                    # latest supported Rails
#   RAILS_VERSION=7.1 ruby script/app_test.rb  # another line; 7.x apps use Sprockets
#   KEEP=1 ruby script/app_test.rb             # keep the app to look at afterwards
require 'bundler'
require 'fileutils'
require 'open3'
require 'tmpdir'

GEM_ROOT = File.expand_path('..', __dir__)
PROBE = File.join(__dir__, 'app_test', 'probe.rb')
DEVISE_PROBE = File.join(__dir__, 'app_test', 'devise_probe.rb')
RAILS_VERSION = ENV.fetch('RAILS_VERSION', '8.1')
SPROCKETS = RAILS_VERSION.start_with?('7.')
MODES = %w[static cdn importmap].freeze
ENGINES = %w[erb haml slim].freeze

def run!(*command, env: {})
  output, status = Open3.capture2e(env, *command, :stdin_data => '')
  return output if status.success?

  abort "#{output}\nFAILED: #{command.join(' ')}"
end

def generate!(*args, env: {})
  run!('bin/rails', 'generate', *args, :env => env)
end

def write_gemfile
  File.write('Gemfile', <<~RUBY)
    source "https://rubygems.org"
    gem "rails", "~> #{RAILS_VERSION}.0"
    gem "#{SPROCKETS ? 'sprockets-rails' : 'propshaft'}"
    gem "sqlite3"#{', "~> 1.4"' if RAILS_VERSION == '7.1'}
    gem "puma"
    gem "importmap-rails"
    gem "turbo-rails"
    gem "stimulus-rails"
    gem "haml", ">= 6"
    gem "slim", ">= 5"
    gem "simple_form", require: false
    gem "devise"
    gem "omniauth"
    gem "twitter-bootstrap-rails", path: #{GEM_ROOT.inspect}
    gem "bootstrap-upgrade", path: #{File.join(GEM_ROOT, 'bootstrap-upgrade').inspect}
  RUBY
end

def create_app
  write_gemfile
  run!('bundle', 'install')
  run!('bundle', 'exec', 'rails', 'new', '.', '--name=app_test', '--force', '--skip-bundle', '--skip-git',
       '--skip-test', '--skip-bootsnap', '--skip-jbuilder')
  write_gemfile # rails new replaced it
  run!('bundle', 'install')
  %w[importmap turbo stimulus].each { |name| run!('bin/rails', "#{name}:install") }

  config = File.read('config/application.rb')
  config.sub!(/^Bundler\.require.*\n/) { |line| %(#{line}require "simple_form" if ENV["SIMPLE_FORM"]\n) }
  config.sub!(/^  class Application.*\n/) { |line| %(#{line}    config.generators.template_engine ENV.fetch("ENGINE", "erb").to_sym\n) }
  File.write('config/application.rb', config)

  generate!('scaffold', 'Task', 'title:string', 'description:text', 'priority:integer', 'completed:boolean', 'due:date')
  File.write('app/models/task.rb', <<~RUBY)
    class Task < ApplicationRecord
      validates :title, presence: true
    end
  RUBY
  File.write('config/routes.rb', <<~RUBY)
    Rails.application.routes.draw do
      root "tasks#index"
      resources :tasks
    end
  RUBY
  run!('bin/rails', 'db:migrate')
end

# The app is reused between runs, so each run also switches from the mode before it.
def test(mode, engine, simple_form)
  puts "\n== #{mode}, #{engine}#{', simple_form' if simple_form}"
  env = { 'ENGINE' => engine, 'SIMPLE_FORM' => (simple_form ? '1' : nil) }
  FileUtils.rm_rf(Dir['app/views/tasks', 'app/views/shared', 'app/views/layouts/application.html.*'])

  generate!('bootstrap:install', mode, '--force', :env => env)
  generate!('bootstrap:layout', '--force', :env => env)
  generate!('bootstrap:themed', 'Tasks', :env => env)
  generate!('bootstrap:partial', :env => env)
  generate!('bootstrap:doctor', :env => env) # exits 1 on an error
  system(env, 'bundle', 'exec', 'ruby', PROBE, mode)
end

def edit(path)
  content = File.read(path)
  changed = yield content
  abort "FAILED: nothing to change in #{path}" if changed == content

  File.write(path, changed)
end

# A User with every Devise module the views have something for.
def add_devise
  generate!('devise:install')
  generate!('devise', 'User')
  edit(Dir['db/migrate/*_devise_create_users.rb'].first) { |migration| migration.gsub(/# (t\.|add_index)/, '\1') }
  File.write('app/models/user.rb', <<~RUBY)
    class User < ApplicationRecord
      devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable,
             :confirmable, :lockable, :omniauthable, omniauth_providers: [:developer]
      validate { errors.add(:base, "Sign-ups are closed") if email == "closed@example.com" }
    end
  RUBY
  edit('config/initializers/devise.rb') { |config| config.sub(/^end\s*\z/, "  config.omniauth :developer\nend\n") }
  edit('config/environments/development.rb') do |config|
    config.sub(/^end\s*\z/, <<~RUBY)
        config.action_mailer.delivery_method = :test
        config.action_mailer.default_url_options = { host: "localhost" }
      end
    RUBY
  end
  run!('bin/rails', 'db:migrate')
end

# A second model, whose views Devise looks for in app/views/admin/users.
def add_namespaced_user
  FileUtils.mkdir_p('app/models/admin')
  File.write('app/models/admin/user.rb', <<~RUBY)
    class Admin::User < ApplicationRecord
      self.table_name = "users"
      devise :database_authenticatable, :registerable, :validatable
    end
  RUBY
  edit('config/routes.rb') do |routes|
    routes.sub(/draw do\n/, %(\\0  namespace(:admin) { devise_for :users, class_name: "Admin::User", module: :devise }\n))
  end
  generate!('bootstrap:devise', 'Admin::User')
end

# The pages don't depend on how Bootstrap is loaded, so this runs once, with the
# last layout the modes above wrote.
def test_devise
  puts "\n== devise"
  add_devise
  generate!('bootstrap:devise')
  return false unless system('bundle', 'exec', 'ruby', DEVISE_PROBE, 'devise')

  puts "\n== devise, scoped views"
  FileUtils.rm_rf('app/views/devise')
  generate!('bootstrap:devise', 'users')
  add_namespaced_user
  edit('config/initializers/devise.rb') { |config| config.sub(/^end\s*\z/, "  config.scoped_views = true\nend\n") }
  system('bundle', 'exec', 'ruby', DEVISE_PROBE, 'users')
end

Bundler.with_unbundled_env do
  dir = Dir.mktmpdir('tbr-app-test')
  begin
    failed = Dir.chdir(dir) do
      puts "Creating a Rails #{RAILS_VERSION} app in #{dir}"
      create_app
      puts run!('bin/rails', 'version')
      importmap_files = %w[config/importmap.rb app/javascript/application.js].to_h { |file| [file, File.read(file)] }

      ENGINES.product(MODES).each_with_index.reject do |(engine, mode), index|
        importmap_files.each { |file, content| File.write(file, content) }
        test(mode, engine, index.odd?)
      end.map { |(engine, mode), _| "#{mode}/#{engine}" } + (test_devise ? [] : ['devise'])
    end
    abort "\nFailed: #{failed.join(', ')}" if failed.any?
    puts "\nAll passed."
  ensure
    ENV['KEEP'] ? puts("Kept #{dir}") : FileUtils.remove_entry(dir)
  end
end
