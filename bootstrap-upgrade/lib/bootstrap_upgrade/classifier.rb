require 'bootstrap_upgrade/to5'

module BootstrapUpgrade
  # Marks a finding "change", or "review" when it may be the project's own code
  # rather than Bootstrap's.
  class Classifier
    # Other scripts use these names too, so they need a Bootstrap trigger nearby.
    SHARED_ATTRIBUTES = %w[data-target data-parent].freeze
    TRIGGERS = %w[data-toggle data-slide data-slide-to data-ride data-spy].freeze

    # table is To5 or To6.
    def initialize(table, stylesheets)
      @table = table
      @stylesheets = stylesheets
    end

    def classify(finding, line)
      reason = review_reason(finding[:found], line)
      reason ? finding.merge(:kind => "review", :reason => reason) : finding.merge(:kind => "change")
    end

    private

    def review_reason(found, line)
      if SHARED_ATTRIBUTES.include?(found)
        return if (To5.data_attributes(line).map(&:first) & TRIGGERS).any?

        %("#{found}" has no Bootstrap attribute such as data-toggle on its line)
      elsif @table::COMMON_WORDS.include?(found) && (file = @stylesheets.defining(found))
        %("#{found}" is defined in #{file})
      end
    end
  end
end
