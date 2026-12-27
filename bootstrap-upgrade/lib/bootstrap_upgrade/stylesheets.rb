require 'bootstrap_upgrade/project'

module BootstrapUpgrade
  # Knows which classes a project's own stylesheets define.
  class Stylesheets
    BLOCK_COMMENT = %r{/\*.*?\*/}m.freeze
    # Not after a colon, so https:// in a url() survives.
    LINE_COMMENT = %r{(?<!:)//.*$}.freeze
    EXTEND = /@extend[^;}\n]*/.freeze
    CLASS_SELECTOR = /\.(-?[a-zA-Z_][\w-]*)/.freeze

    # files are relative to root.
    def initialize(root, files)
      @root = root
      @files = files
    end

    # The first stylesheet that defines the class, or nil.
    def defining(name)
      definitions[name]
    end

    private

    def definitions
      @definitions ||= @files.each_with_object({}) do |file, found|
        classes(file).each { |name| found[name] ||= file }
      end
    end

    def classes(file)
      css = Project.read(File.join(@root, file)).gsub(BLOCK_COMMENT, " ")
      css = css.gsub(LINE_COMMENT, "") unless File.extname(file) == ".css"
      css.gsub(EXTEND, "").scan(CLASS_SELECTOR).flatten.uniq
    rescue SystemCallError
      []
    end
  end
end
