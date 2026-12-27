require 'bootstrap_upgrade/classifier'
require 'bootstrap_upgrade/project'
require 'bootstrap_upgrade/stylesheets'
require 'bootstrap_upgrade/to5'
require 'bootstrap_upgrade/to6'
require 'bootstrap_upgrade/version'

module BootstrapUpgrade
  # Scans a project and returns the report that --json prints.
  class Checker
    TABLES = { 5 => To5, 6 => To6 }.freeze
    # Bump when a key changes meaning or goes away.
    SCHEMA = 1

    # warn is called with a message for each file that can't be read.
    def initialize(path, to:, cwd: Dir.pwd, warn: ->(_message) {})
      @project = Project.new(path, :to => to, :cwd => cwd)
      @to = to
      @warn = warn
    end

    def result
      scanned = 0
      findings = @project.files.flat_map do |file|
        text = read(file)
        next [] unless text

        scanned += 1
        findings_in(file, text)
      end

      {
        :schema => SCHEMA,
        :version => VERSION,
        :to => @to,
        :summary => { :files => scanned, :change => count(findings, "change"), :review => count(findings, "review") },
        :findings => findings
      }
    end

    private

    # Files come sorted and are scanned from the top, so findings are in order.
    def findings_in(file, text)
      lines = text.lines
      TABLES.fetch(@to).scan(text, File.extname(file)).map do |finding|
        { :file => file }.merge(classifier.classify(finding, lines[finding[:line] - 1]))
      end
    end

    def classifier
      @classifier ||= Classifier.new(TABLES.fetch(@to), Stylesheets.new(@project.stylesheet_root, @project.stylesheets))
    end

    def read(file)
      @project.read(file)
    rescue SystemCallError => e
      @warn.call("Skipped #{file}: #{e.message}")
      nil
    end

    def count(findings, kind)
      findings.count { |finding| finding[:kind] == kind }
    end
  end
end
