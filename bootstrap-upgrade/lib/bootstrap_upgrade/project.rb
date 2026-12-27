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
    SKIPPED_DIRS = %w[node_modules bower_components vendor tmp log coverage dist build].freeze
    SKIPPED_PATHS = %w[public/assets twitter/bootstrap].freeze
    # Any of these marks the root of a project.
    ROOT_MARKERS = %w[Gemfile package.json .git].freeze
    BOOTSTRAP_BANNER = %r{/\*!\s*\*?\s*Bootstrap\s+(?:[\w.]+\s+)*v\d}.freeze

    def self.read(path)
      File.read(path, :encoding => "UTF-8").scrub
    end

    # Links are resolved, so a project gives the same result by any route.
    def initialize(path, to:, cwd: Dir.pwd)
      @path = path
      @to = to
      @cwd = real(cwd)
      @full_path = real(path, @cwd)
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

    # The project the path belongs to, so checking app/views still sees the classes
    # that app/assets defines. With no marker to go by, the working directory if the
    # path is inside it.
    def stylesheet_root
      @stylesheet_root ||= marked_root || (inside?(@full_path, @cwd) ? @cwd : directory)
    end

    private

    # In a C locale paths are US-ASCII, or raw bytes on Ruby 2.6, and JSON can't
    # print those.
    def utf8(path)
      path.dup.force_encoding("UTF-8")
    end

    def real(path, base = nil)
      full = File.expand_path(path, base)
      utf8(File.exist?(full) ? File.realpath(full) : full)
    end

    def file?
      File.file?(@full_path)
    end

    def directory
      file? ? File.dirname(@full_path) : @full_path
    end

    def inside?(path, parent)
      path == parent || path.start_with?(File.join(parent, ""))
    end

    # The nearest directory at or above the path that has a marker. Stops at the home
    # directory, which may be a dotfiles repository.
    def marked_root
      return @marked_root if defined?(@marked_root)

      @marked_root = find_marked_root
    end

    def find_marked_root
      candidate = directory
      until candidate == home || candidate == File.dirname(candidate)
        return candidate if ROOT_MARKERS.any? { |marker| File.exist?(File.join(candidate, marker)) }

        candidate = File.dirname(candidate)
      end
    end

    def home
      @home ||= real(Dir.home)
    rescue ArgumentError
      # Some containers run as a user without one.
      nil
    end

    # Every file below root that no skip rule covers, relative to root and sorted.
    def walk(root)
      files_below(root, "").sort
    end

    # Links to directories aren't followed, as they can lead out of the project or
    # round in circles. Directories that can't be listed are passed over.
    def files_below(root, relative)
      Dir.children(File.join(root, relative), :encoding => "UTF-8").flat_map do |name|
        child = relative.empty? ? name : File.join(relative, name)
        full = File.join(root, child)
        if File.directory?(full)
          skip_directory?(child) || File.symlink?(full) ? [] : files_below(root, child)
        else
          File.file?(full) && !name.include?(".min.") ? [child] : []
        end
      end
    rescue SystemCallError
      []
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
      # Without a marker, the root may itself be the helpers directory.
      base = marked_root || File.dirname(stylesheet_root)
      directories = File.dirname(File.join(@full_path, file)).delete_prefix(base).split("/")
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
