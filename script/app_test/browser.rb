# Helpers for the probes, which load pages and submit forms in the app that
# script/app_test.rb creates. Load the app's environment first.
require 'nokogiri'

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
