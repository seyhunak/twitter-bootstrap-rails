require 'find'

module BootstrapUpgrade
  # Decides which files of a project to scan, and reads them.
  class Project
    MARKUP = %w[.erb .haml .slim .html].freeze
    SCRIPTS = %w[.js .mjs .ts].freeze
    STYLES = %w[.css .scss .sass].freeze
    # Less is never scanned, but it can define the project's own classes.
    STYLESHEETS = (STYLES + %w[.less]).freeze

    # Ruby is only scanned here. Elsewhere `data: { parent: ... }` isn't markup.
    RUBY_DIRS = %w[views helpers components inputs].freeze
    SKIPPED_DIRS = %w[node_modules vendor tmp log coverage dist build].freeze
    SKIPPED_PATHS = %w[public/assets twitter/bootstrap].freeze
    BOOTSTRAP_BANNER = %r{/\*!\s*\*?\s*Bootstrap\s+(?:[\w.]+\s+)*v\d}.freeze

    def self.read(path)
      File.read(path, :encoding => "UTF-8").scrub
    end

    def initialize(path, to:, cwd: Dir.pwd)
      @path = path
      @to = to
      # Find tags the names it returns like the path it is given. In a C locale that
      # would otherwise be US-ASCII, and JSON couldn't print them.
      @cwd = utf8(File.expand_path(cwd))
      @full_path = utf8(File.expand_path(utf8(path), @cwd))
    end

    # Relative to the path, or the path as given when it is a file.
    def files
      return [@path] if file?

      walk(@full_path).select { |file| scan?(file) }
    end

    def read(file)
      self.class.read(file? ? @full_path : File.join(@full_path, file))
    end

    # Relative to stylesheet_root.
    def stylesheets
      walk(stylesheet_root).select do |file|
        STYLESHEETS.include?(File.extname(file)) && !bootstrap?(File.join(stylesheet_root, file))
      end
    end

    # The working directory when the path is inside it, so checking app/views
    # still sees the classes that app/assets defines.
    def stylesheet_root
      return @cwd if inside_cwd?

      file? ? File.dirname(@full_path) : @full_path
    end

    private

    def utf8(path)
      path.dup.force_encoding("UTF-8")
    end

    def file?
      File.file?(@full_path)
    end

    def inside_cwd?
      @full_path == @cwd || @full_path.start_with?(File.join(@cwd, ""))
    end

    # Every file below root that no skip rule covers, relative to root and sorted.
    def walk(root)
      prefix = File.join(root, "")
      found = []
      Find.find(root) do |full|
        next if full == root

        relative = full.delete_prefix(prefix)
        if File.directory?(full)
          Find.prune if skip_directory?(relative)
        elsif File.file?(full) && !File.basename(full).include?(".min.")
          found << relative
        end
      end
      found.sort
    end

    def skip_directory?(relative)
      name = File.basename(relative)
      name.start_with?(".") || SKIPPED_DIRS.include?(name) ||
        SKIPPED_PATHS.any? { |path| "/#{relative}".end_with?("/#{path}") }
    end

    def scan?(file)
      extension = File.extname(file)
      return true if MARKUP.include?(extension)
      return ruby_markup?(file) if extension == ".rb"

      @to == 6 && (SCRIPTS + STYLES).include?(extension) && !bootstrap?(File.join(@full_path, file))
    end

    def ruby_markup?(file)
      base = inside_cwd? ? @full_path.delete_prefix(@cwd) : File.basename(@full_path)
      directories = File.dirname(File.join(base, file)).split("/")
      (directories & RUBY_DIRS).any?
    end

    # Bootstrap's own files, wherever they were copied to.
    def bootstrap?(full)
      File.binread(full, 500).to_s.match?(BOOTSTRAP_BANNER)
    rescue SystemCallError
      false
    end
  end
end
