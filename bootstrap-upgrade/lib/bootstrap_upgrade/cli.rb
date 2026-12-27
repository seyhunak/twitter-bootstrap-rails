require 'json'
require 'optparse'
require 'bootstrap_upgrade/checker'
require 'bootstrap_upgrade/version'

module BootstrapUpgrade
  # Parses the command line, prints the report and returns an exit code.
  class CLI
    NOTHING_TO_CHANGE = 0
    CHANGES_FOUND = 1
    USAGE_ERROR = 2

    UsageError = Class.new(StandardError)

    def initialize(stdout:, stderr:, cwd: Dir.pwd)
      @stdout = stdout
      @stderr = stderr
      @cwd = cwd
    end

    def run(argv)
      options = { :to => "5" }
      arguments = parser(options).parse(argv)
      return say(VERSION) if options[:version]
      return say(parser({}).help) if options[:help]

      check(path_from(arguments), options)
    rescue OptionParser::ParseError, UsageError => e
      @stderr.puts "bootstrap-upgrade: #{e.message}", "Run bootstrap-upgrade --help for usage."
      USAGE_ERROR
    end

    private

    def parser(options)
      OptionParser.new do |o|
        o.banner = "Usage: bootstrap-upgrade check [PATH] [options]\n\n" \
                   "Lists the Bootstrap code to change before upgrading. PATH is a file or directory\n" \
                   "and defaults to the current one. Never edits files.\n\n"
        o.on("--to=VERSION", %w[5 6], "5 (default) finds Bootstrap 2, 3 and 4 code,", "6 finds Bootstrap 5 code") { |v| options[:to] = v }
        o.on("--review", "Also list findings that may be your own classes") { options[:review] = true }
        o.on("--json", "Print the report as JSON") { options[:json] = true }
        o.on("--version", "Print the version") { options[:version] = true }
        o.on("--help", "Print this help") { options[:help] = true }
        o.separator "\nExits 1 if there is anything to change, 0 if not, and 2 if the command is wrong."
      end
    end

    def path_from(arguments)
      command, path, *extra = arguments
      raise UsageError, "no command given" unless command
      raise UsageError, "unknown command: #{command}" unless command == "check"
      raise UsageError, "only one path can be checked at a time" if extra.any?

      # Command-line arguments are tagged with the locale's encoding.
      path = (path || ".").dup.force_encoding("UTF-8")
      raise UsageError, "no such file or directory: #{path}" unless File.exist?(File.expand_path(path, @cwd))

      path
    end

    def check(path, options)
      result = Checker.new(path, :to => options[:to].to_i, :cwd => @cwd, :warn => @stderr.method(:puts)).result

      options[:json] ? say(JSON.pretty_generate(result)) : print_report(result, path, options[:review])
      result[:summary][:change].zero? ? NOTHING_TO_CHANGE : CHANGES_FOUND
    end

    def print_report(result, path, list_reviews)
      files = result[:summary][:files]
      return say("No files to check in #{path}.") if files.zero?
      return say("No outdated Bootstrap code found in #{files} #{files == 1 ? 'file' : 'files'}.") if result[:findings].empty?

      changes, reviews = result[:findings].partition { |finding| finding[:kind] == "change" }
      print_findings(changes)
      if list_reviews && reviews.any?
        say "To review:", ""
        print_findings(reviews)
      end

      hint = " (--review to list)" if reviews.any? && !list_reviews
      say "#{changes.size} to change, #{reviews.size} to review#{hint}"
      reviews.map { |finding| finding[:reason] }.uniq.each { |reason| say "Review: #{reason}" }
    end

    def print_findings(findings)
      line_width = findings.map { |finding| finding[:line].to_s.size }.max
      name_width = findings.map { |finding| finding[:found].size }.max

      findings.group_by { |finding| finding[:file] }.each do |file, in_file|
        say file
        in_file.each do |finding|
          say "  #{finding[:line].to_s.rjust(line_width)}  #{finding[:found].ljust(name_width)} -> #{finding[:replacement]}"
        end
        say ""
      end
    end

    def say(*lines)
      @stdout.puts(*lines)
      NOTHING_TO_CHANGE
    end
  end
end
