require 'spec_helper'
require 'action_view'
require 'active_model'

describe Bootstrap::Generators::DeviseGenerator do
  pages = %w[sessions/new registrations/new registrations/edit passwords/new passwords/edit
             confirmations/new unlocks/new shared/_links shared/_error_messages]

  before { stub_const("Devise", Module.new) }

  def written
    Dir.glob("**/*", :base => destination_path("app/views")).select { |file| File.file?(destination_path("app/views/#{file}")) }
  end

  it "writes every page and partial, and nothing else" do
    run_generator(described_class)

    expect(written).to match_array(pages.map { |page| "devise/#{page}.html.erb" })
  end

  { "users" => "users", "User" => "users", "Admin::User" => "admin/users" }.each do |scope, dir|
    it "writes #{scope} views to #{dir}" do
      output = run_generator(described_class, [scope])
      page = read_destination("app/views/#{dir}/registrations/new.html.erb")

      expect(written).to match_array(pages.map { |name| "#{dir}/#{name}.html.erb" })
      expect(page).to include(%{render "#{dir}/shared/links"}).and include(%{render "#{dir}/shared/error_messages"})
      expect(page).not_to include("devise/shared")
      expect(read_destination("app/views/#{dir}/shared/_links.html.erb")).to include('t("devise.shared.links.sign_in"')
      expect(output).to include("config.scoped_views = true")
    end
  end

  it "treats an empty scope as no scope" do
    output = run_generator(described_class, [""])

    expect(written).to match_array(pages.map { |page| "devise/#{page}.html.erb" })
    expect(output).not_to include("scoped_views")
  end

  it "doesn't mention scoped views without a scope" do
    expect(run_generator(described_class)).not_to include("scoped_views")
  end

  it "writes only the pages asked for, and the shared partials" do
    run_generator(described_class, %w[--views=sessions passwords])

    expect(written).to match_array(%w[sessions/new passwords/new passwords/edit shared/_links shared/_error_messages]
      .map { |page| "devise/#{page}.html.erb" })
  end

  it "rejects an unknown page and says what is available" do
    expect { run_generator(described_class, %w[--views=sessions mailer]) }
      .to raise_error(Rails::Generators::Error, /"mailer".*confirmations, passwords, registrations, sessions, unlocks/)
    expect(written).to be_empty
  end

  it "stops when Devise isn't installed" do
    hide_const("Devise")

    expect { run_generator(described_class) }.to raise_error(Rails::Generators::Error, /bundle add devise/)
    expect(written).to be_empty
  end

  it "warns on a Bootstrap NES app" do
    Twitter::Bootstrap::Rails.asset_mode = :nes

    expect(run_generator(described_class)).to include("Bootstrap 5 markup")
  end

  describe "the note about flash messages" do
    let(:note) { "bootstrap_flash" }

    { "erb" => "<body><%= yield %></body>", "haml" => "%body= yield", "slim" => "body\n  == yield" }.each do |engine, layout|
      it "appears when the #{engine} layout shows none" do
        write_destination("app/views/layouts/application.html.#{engine}", layout)

        expect(run_generator(described_class)).to include(note)
      end
    end

    ["<%= bootstrap_flash %>", "<% flash.each do |type, message| %>", %{<p class="alert"><%= alert %></p>}, "%p.alert= alert",
     "<%= tag.div(notice) %>", "= content_tag :p, alert", "<% [notice, alert].compact.each do |message| %>"].each do |code|
      it "doesn't appear when the layout has #{code}" do
        write_destination("app/views/layouts/application.html.erb", code)

        expect(run_generator(described_class)).not_to include(note)
      end
    end

    [%{<div class="alert alert-info">Beta</div>}, "div class=alert Beta", ".alert.alert-info Beta"].each do |code|
      it "isn't fooled by an unrelated alert class in #{code}" do
        write_destination("app/views/layouts/application.html.erb", code)

        expect(run_generator(described_class)).to include(note)
      end
    end

    it "doesn't claim more than it checked, or give ERB to a Haml app" do
      write_destination("app/views/layouts/application.html.haml", "%body= yield")
      output = run_generator(described_class)

      expect(output).to include("Couldn't find flash messages in your application layout")
      expect(output).not_to include("<%=")
    end

    it "doesn't appear without an application layout" do
      expect(run_generator(described_class)).not_to include(note)
    end
  end

  describe "the errors partial" do
    let(:account) do
      stub_const("Account", Class.new { include ActiveModel::Model; attr_accessor :email, :reset_password_token })
      Account.new.tap do |account|
        account.errors.add(:email, "is taken")
        account.errors.add(:reset_password_token, "has expired")
        account.errors.add(:base, "Sign-ups are closed")
      end
    end

    before { run_generator(described_class) }

    def render_errors(**locals)
      view = ActionView::Base.with_empty_template_cache.with_view_paths([destination_path("app/views")])
      view.render(:partial => "devise/shared/error_messages", :locals => { :resource => account, **locals })
    end

    it "lists only errors that aren't beside a field, and counts only those" do
      html = render_errors(:fields => [:email])

      expect(html).to include("Reset password token has expired").and include("Sign-ups are closed").and include("2 errors")
      expect(html).not_to include("Email is taken")
    end

    it "lists every error when it isn't told the fields" do
      expect(render_errors).to include("Email is taken").and include("Sign-ups are closed").and include("3 errors")
    end

    it "shows nothing when every error is beside a field" do
      expect(render_errors(:fields => [:email, :reset_password_token, :base]).strip).to be_empty
    end
  end
end
