require 'rails/generators'
require 'generators/bootstrap/bootstrap5_markup'

module Bootstrap
  module Generators
    # Copies Bootstrap 5 versions of Devise's pages into the app. Inside this
    # namespace Devise itself is ::Devise.
    class DeviseGenerator < ::Rails::Generators::Base
      include Bootstrap5Markup

      VIEWS = %w[confirmations passwords registrations sessions unlocks].freeze

      source_root File.expand_path("../templates", __FILE__)
      desc "Writes Bootstrap 5 views for Devise"

      argument :scope, :type => :string, :required => false, :default => nil,
                       :desc => "The model to write views for, such as users. Needs config.scoped_views = true"
      class_option :views, :type => :array, :default => VIEWS,
                           :desc => "Only write these pages (#{VIEWS.join(', ')})"

      def check_devise
        return if defined?(::Devise)

        raise ::Rails::Generators::Error,
          "Devise isn't installed. Install it first (`bundle add devise && bin/rails g devise:install`)."
      end

      def check_views
        unknown = options[:views] - VIEWS
        return if unknown.empty?

        raise ::Rails::Generators::Error,
          "Unknown views: #{unknown.map(&:inspect).join(', ')}. Available: #{VIEWS.join(', ')}"
      end

      def copy_views
        warn_if_nes

        # Every page renders at least one of the shared partials.
        [*options[:views].uniq, "shared"].each do |name|
          Dir.glob("#{name}/*.html.erb", :base => self.class.source_root).sort.each do |file|
            copy_file(file, "app/views/#{target}/#{file}") { |content| content.gsub("devise/shared", "#{target}/shared") }
          end
        end
      end

      def explain
        if scope
          say "Set `config.scoped_views = true` in config/initializers/devise.rb, or Devise won't use app/views/#{target}."
        end
        return unless layout_without_flash?

        say "Your application layout doesn't show flash messages, so people won't see Devise's, " \
            "such as \"Invalid email or password\". Add <%= bootstrap_flash %> to it."
      end

      private

      def target
        scope ? scope.underscore.pluralize : "devise"
      end

      # Devise's README suggests `notice` and `alert`, so those count as well.
      def layout_without_flash?
        layouts = Dir.glob(File.join(destination_root, "app/views/layouts/application.html.*"))
        layouts.any? && layouts.none? { |path| File.read(path, :encoding => "UTF-8").scrub.match?(/flash|=\s*(notice|alert)\b/) }
      end
    end
  end
end
