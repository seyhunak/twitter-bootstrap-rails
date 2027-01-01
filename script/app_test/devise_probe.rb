# script/app_test.rb runs this from the app it creates, after adding Devise:
# bundle exec ruby devise_probe.rb VIEWS, where VIEWS is the directory the pages are in.
require File.expand_path('config/environment')
require_relative 'browser'

VIEWS = ARGV.fetch(0)
PASSWORD = 'password123'

def form(action)
  page.css("main form, form").find { |node| node['action'] == action } || Nokogiri::HTML.fragment('<form></form>').at_css('form')
end

# Devise redirects after most forms. The message is on the page that follows.
def follow
  SESSION.follow_redirect! while SESSION.response.redirect?
end

def alerts
  page.css('.alert').map { |node| node.text.squish }.join(' | ')
end

def check_page(path)
  document = visit(path)
  check "#{path} is a Bootstrap page", document.at_css('.card form .btn.btn-primary').present?
  check "#{path} has no missing translations", !document.to_html.match?(/translation[_ ]missing/i)
end

def log_in(password)
  visit '/users/sign_in'
  submit form('/users/sign_in'), 'user[email]' => 'ada@example.com', 'user[password]' => password
  follow
end

def check_sign_up
  visit '/users/sign_up'
  submit form('/users'), 'user[email]' => 'nope', 'user[password]' => 'x', 'user[password_confirmation]' => 'y'
  errors = page.css('.invalid-feedback').map { |node| node.text.strip }
  check 'sign up shows each error under its field',
        errors == ['is invalid', 'is too short (minimum is 6 characters)', "doesn't match Password"]
  check 'sign up marks the invalid fields', page.css('input.is-invalid').size == 3
  check "sign up doesn't repeat them at the top", page.at_css('.alert-danger').nil?

  submit form('/users'), 'user[email]' => 'closed@example.com', 'user[password]' => PASSWORD, 'user[password_confirmation]' => PASSWORD
  check 'an error with no field is listed once, at the top',
        page.css('.alert-danger li').map { |node| node.text.strip } == ['Sign-ups are closed'] && page.at_css('.invalid-feedback').nil?

  submit form('/users'), 'user[email]' => 'ada@example.com', 'user[password]' => PASSWORD, 'user[password_confirmation]' => PASSWORD
  user = User.find_by(:email => 'ada@example.com')
  check 'sign up creates an account', user&.confirmed? == false

  SESSION.get ActionMailer::Base.deliveries.last.to_s[%r{/users/confirmation\?confirmation_token=[\w-]+}]
  check 'the emailed link confirms it', user&.reload&.confirmed?
end

def check_log_in
  log_in 'wrong password'
  check 'a failed log-in says why', alerts.match?(/invalid email or password/i)
  log_in PASSWORD
  check 'log-in works', alerts.include?('Signed in successfully')
end

def check_account
  check_page '/users/edit'
  submit form('/users'), 'user[email]' => 'new@example.com', 'user[current_password]' => ''
  check 'editing needs the current password', page.css('.invalid-feedback').map { |node| node.text.strip } == ["can't be blank"]
  submit form('/users'), 'user[email]' => 'new@example.com', 'user[current_password]' => PASSWORD
  user = User.find_by!(:email => 'ada@example.com')
  check 'editing the email waits for confirmation', user.unconfirmed_email == 'new@example.com'

  user.update_column(:unconfirmed_email, '<b>x</b>@example.com')
  visit '/users/edit'
  check "the waiting email is shown, and escaped", page.css('.form-text').any? { |node| node.text.include?('<b>x</b>@example.com') }

  cancel = page.css('form').find { |node| node.at_css('.btn-outline-danger') }
  check 'cancelling asks first', cancel&.at_css('[data-turbo-confirm]').present?
  submit cancel if cancel
  check 'cancelling deletes the account', User.none?
end

def check_reset_password
  visit '/users/password/edit?reset_password_token=bad'
  check 'new password page is a Bootstrap page', page.at_css('.card form .btn.btn-primary').present?
  submit form('/users/password'), 'user[password]' => PASSWORD, 'user[password_confirmation]' => PASSWORD
  check 'a bad reset link is explained once', page.css('.alert-danger li').map { |node| node.text.strip } == ['Reset password token is invalid']
end

def check_omniauth
  button = visit('/users/sign_in').css('button, input[type=submit]').find { |node| (node['value'] || node.text) == 'Sign in with Developer' }
  check 'OmniAuth button skips Turbo', button&.[]('data-turbo') == 'false'
  check 'OmniAuth button is a Bootstrap button', button&.[]('class').to_s.include?('btn-outline-secondary')
end

def check_namespaced_model
  check_page '/admin/users/sign_in'
  check_page '/admin/users/sign_up'
  submit form('/admin/users'), 'admin_user[email]' => 'nope'
  check 'a namespaced model shows errors under its fields', page.css('.invalid-feedback').size == 2 && page.at_css('.alert-danger').nil?
end

User.delete_all
check 'the views are the generated ones', Dir['app/views/{devise,users}'] == ["app/views/#{VIEWS}"]
%w[/users/sign_in /users/sign_up /users/password/new /users/confirmation/new /users/unlock/new].each { |path| check_page path }
check_sign_up
check_log_in
check_account
check_reset_password
check_omniauth
check_namespaced_model if VIEWS == 'users'

exit 1 if $failures.positive?
