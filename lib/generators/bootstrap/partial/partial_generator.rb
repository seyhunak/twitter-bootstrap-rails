require 'rails/generators'

module Bootstrap
  module Generators
    class PartialGenerator < ::Rails::Generators::Base
      PARTIALS = %w[navbar navbar-devise login].freeze

      source_root File.expand_path("../templates", __FILE__)
      desc "This generator generates bootstrap HTML partials"
      argument :component_name, :type => :string, :default => PARTIALS.first,
               :banner => PARTIALS.join(" | ")

      # The partials are ERB whatever the app's template engine is, like the snippet
      # generators' output. Haml and Slim apps can render them.
      def generate_partial
        unless PARTIALS.include?(component_name)
          raise ::Rails::Generators::Error,
            "Unknown partial #{component_name.inspect}. Expected one of #{PARTIALS.join(', ')}."
        end

        copy_file "_#{component_name}.html.erb", "app/views/shared/_#{component_name}.html.erb"
      end
    end
  end
end
