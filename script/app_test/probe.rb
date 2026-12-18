# script/app_test.rb runs this from the app it creates: bundle exec ruby probe.rb MODE
# Not `rails runner`: Rails 8.1 loses its execution context when requests run inside it.
require File.expand_path('config/environment')
require 'nokogiri'

MODE = ARGV.fetch(0)
VERSION = Twitter::Bootstrap::Rails::BOOTSTRAP_VERSION
$failures = 0

def check(label, passed)
  $failures += 1 unless passed
  puts "#{passed ? 'ok  ' : 'FAIL'} #{label}"
end

SESSION = ActionDispatch::Integration::Session.new(Rails.application)
SESSION.host! 'localhost'

def page
  Nokogiri::HTML(SESSION.response.body)
end

def visit(path)
  SESSION.get path
  return page if SESSION.response.status == 200

  error = page.css('h1, h2, .exception-message').map { |node| node.text.squish }.uniq.join(' | ')
  check "GET #{path} returned #{SESSION.response.status}: #{error[0, 400]}", false
  exit 1
end

# Submits a form the way a browser would, hidden fields and CSRF token included.
def submit(form, values = {})
  fields = form.css('input[name], textarea[name], button[name]')
               .reject { |field| field['type'] == 'checkbox' && !field['checked'] }
               .to_h { |field| [field['name'], field['value'].to_s] }
  SESSION.post form['action'], :params => URI.encode_www_form(fields.merge(values))
end

def serves_bootstrap?(path)
  return false unless path&.start_with?('/')

  SESSION.get path
  SESSION.response.status == 200 && SESSION.response.body.match?(/Bootstrap\s+v#{Regexp.escape(VERSION)}/)
end

def check_assets
  layout = visit('/')
  styles = layout.css('link[rel=stylesheet]').map { |link| link['href'] }
  scripts = layout.css('script[src]').map { |script| script['src'] }
  importmap = JSON.parse(layout.at_css('script[type=importmap]')&.text || '{}').fetch('imports', {})

  SESSION.get importmap['application'] if importmap['application']
  application_js = SESSION.response.body
  check "the app's own JavaScript is served", application_js.match?(%r{^import "@hotwired/turbo-rails"})

  if MODE == 'cdn'
    cdn = "https://cdn.jsdelivr.net/npm/bootstrap@#{VERSION}/"
    check 'stylesheet comes from the CDN', styles.any? { |url| url.start_with?(cdn) }
    check 'JavaScript comes from the CDN', scripts.any? { |url| url.start_with?(cdn) }
    return
  end

  check 'stylesheet is served', styles.any? { |url| serves_bootstrap?(url) }
  if MODE == 'importmap'
    check 'ES module is served', serves_bootstrap?(importmap['bootstrap'])
    check 'bundle is not loaded too', scripts.none? { |url| serves_bootstrap?(url) }
    check 'application.js imports Bootstrap', application_js.match?(/^import "bootstrap"/)
  else
    check 'JavaScript bundle is served', scripts.any? { |url| serves_bootstrap?(url) }
  end
end

def check_form
  form = -> { visit('/tasks/new').at_css('main form, form[action="/tasks"]') }
  field = ->(name) { form.call.at_css("[name='task[#{name}]']:not([type=hidden])") }

  check 'text column is a textarea', field['description']&.name == 'textarea'
  check 'integer column is a number field', field['priority']&.[]('type') == 'number'
  check 'boolean column is a checkbox', field['completed']&.[]('type') == 'checkbox'
  unless defined?(SimpleForm) # simple_form uses selects for dates
    check 'date column is a date field', field['due']&.[]('type') == 'date'
    check 'checkbox uses form-check', field['completed']&.ancestors('.form-check')&.any?
  end

  submit form.call, 'task[title]' => ''
  errors = page.css('.invalid-feedback, span.error').map { |node| node.text.strip }
  check 'invalid form shows its error once', SESSION.response.status == 422 && errors == ["can't be blank"]

  submit form.call, 'task[title]' => 'ticked', 'task[completed]' => '1'
  check 'ticked checkbox saves true', Task.find_by(:title => 'ticked')&.completed == true
  submit form.call, 'task[title]' => 'unticked'
  check 'unticked checkbox saves false', Task.find_by(:title => 'unticked')&.completed == false
end

def check_delete
  ['/tasks', nil].each do |path|
    task = Task.create!(:title => 'delete me')
    name = path ? 'index' : 'show'
    document = visit(path || "/tasks/#{task.id}")
    check "#{name} has no missing translations", document.css('.translation_missing').empty?

    form = document.css("form[action='/tasks/#{task.id}']").find { |node| node.at_css('[name=_method][value=delete]') }
    check "#{name} asks before deleting", form&.[]('data-turbo-confirm').present?
    submit form if form
    check "#{name} deletes", !Task.exists?(task.id)
  end
end

Task.delete_all
check_assets
check_form
check_delete
visit "/tasks/#{Task.create!(:title => 'edit me').id}/edit"
navbar = ApplicationController.render(:inline => '<%= render "shared/navbar" %>')
check 'navbar partial renders', Nokogiri::HTML(navbar).at_css('.navbar-brand')&.text == 'App'

exit 1 if $failures.positive?
