require 'twitter/bootstrap/rails/config'

module Bootstrap
  module Generators
    # How a host app loads JavaScript. `install` and `layout` have to agree on it.
    module HostJavascript
      private

      def importmap_app?
        File.exist?(File.join(destination_root, "config/importmap.rb"))
      end

      # Propshaft has no `require` directives, so the layout links Bootstrap's bundle by
      # name. So does a Sprockets app on importmap (the Rails 7 default): creating
      # app/assets/javascripts/application.js there would make Sprockets serve it instead
      # of app/javascript/application.js, and Turbo and Stimulus would stop loading.
      def link_bundle_by_name?
        return true if Twitter::Bootstrap::Rails.propshaft?

        importmap_app? && !File.exist?(File.join(destination_root, "app/assets/javascripts/application.js"))
      end
    end
  end
end
