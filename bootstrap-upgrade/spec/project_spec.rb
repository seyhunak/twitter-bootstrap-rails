require 'spec_helper'

describe BootstrapUpgrade::Project do
  def project(path = ".", to: 5, cwd: root)
    described_class.new(path, to: to, cwd: cwd)
  end

  describe "#files" do
    it "scans markup, and Ruby only where views are written" do
      write "app/views/a.html.erb"; write "app/views/b.html.haml"; write "c.slim"; write "d.html"
      write "app/helpers/h.rb"; write "app/components/c.rb"; write "app/inputs/i.rb"
      write "app/models/m.rb"; write "app/javascript/x.js"

      expect(project.files).to eq(%w[app/components/c.rb app/helpers/h.rb app/inputs/i.rb
                                     app/views/a.html.erb app/views/b.html.haml c.slim d.html])
    end

    it "adds scripts and stylesheets for Bootstrap 6" do
      %w[a.js b.mjs c.ts d.css e.scss f.sass].each { |f| write f }

      expect(project(to: 6).files).to eq(%w[a.js b.mjs c.ts d.css e.scss f.sass])
    end

    it "skips dependencies, build output and vendored Bootstrap" do
      %w[.git node_modules bower_components vendor tmp log coverage dist build public/assets x/twitter/bootstrap].each { |d| write "#{d}/a.html" }
      write "site.min.js"
      write "boot.css", "@charset \"UTF-8\";/*!\n * Bootstrap  v5.3.9 (https://getbootstrap.com/)\n */"
      write "mine.css", "/* Overrides for Bootstrap v5 */"

      expect(project(to: 6).files).to eq(%w[mine.css])
    end

    it "applies skip rules below the path only" do
      write "vendor/.worktrees/app/a.html"

      expect(project(cwd: File.join(root, "vendor/.worktrees/app")).files).to eq(%w[a.html])
      expect(project("vendor/.worktrees/app").files).to eq(%w[a.html])
    end

    it "scans Ruby files when the path is below helpers" do
      write "app/helpers/admin/x.rb"

      expect(project("app/helpers/admin").files).to eq(%w[x.rb])
    end

    it "scans Ruby files wherever in the project it is run from" do
      write "Gemfile"
      write "app/helpers/admin/x.rb"
      write "app/views/a.html"
      helpers = File.join(root, "app/helpers")

      expect(project(cwd: helpers).files).to eq(%w[admin/x.rb])
      expect(project("admin", cwd: helpers).files).to eq(%w[x.rb])
      expect(project("../helpers/admin", cwd: File.join(root, "app/views")).files).to eq(%w[x.rb])
    end

    it "scans a helpers directory with no project around it" do
      write "helpers/x.rb"
      write "elsewhere/a.html"

      expect(project(File.join(root, "helpers"), cwd: File.join(root, "elsewhere")).files).to eq(%w[x.rb])
      expect(project(cwd: File.join(root, "helpers")).files).to eq(%w[x.rb])
    end

    it "works without a home directory" do
      write "a.html"
      allow(Dir).to receive(:home).and_raise(ArgumentError, "couldn't find HOME environment")

      expect(project.stylesheet_root).to eq(root)
    end

    it "scans a directory given through a symlink" do
      write "site/a.html"
      File.symlink(File.join(root, "site"), File.join(root, "link"))

      expect(project("link").files).to eq(%w[a.html])
    end

    it "doesn't follow symlinks below the path" do
      write "site/a.html"
      File.symlink(root, File.join(root, "site/loop"))

      expect(project("site").files).to eq(%w[a.html])
    end

    it "carries on past a directory the system won't let it list" do
      write "a/a.html"
      write "b/b.html"
      allow(Dir).to receive(:children).and_call_original
      allow(Dir).to receive(:children).with(File.join(root, "a"), any_args).and_raise(Errno::EPERM)

      expect(project.files).to eq(%w[b/b.html])
    end

    it "always scans a file given by name" do
      write "app/models/m.rb"

      expect(project("app/models/m.rb").files).to eq(%w[app/models/m.rb])
    end
  end

  describe "#read" do
    it "reads UTF-8 whatever the locale" do
      write "a.html", "<p>ü</p>"
      default, verbose = Encoding.default_external, $VERBOSE
      $VERBOSE = nil
      Encoding.default_external = Encoding::US_ASCII

      text = project.read("a.html")
      expect(text.encoding).to eq(Encoding::UTF_8)
      expect(text).to eq("<p>ü</p>")
    ensure
      Encoding.default_external = default
      $VERBOSE = verbose
    end

    it "scrubs invalid bytes" do
      write "a.html", "caf\xE9"

      expect(project.read("a.html")).to be_valid_encoding
    end

    it "raises when a file can't be read" do
      expect { project.read("gone.html") }.to raise_error(SystemCallError)
    end
  end

  describe "#stylesheets" do
    before { write "app/assets/stylesheets/common.scss" }

    it "reads them from the working directory when the path is inside it" do
      write "app/views/a.html"

      expect(project("app/views").stylesheets).to eq(%w[app/assets/stylesheets/common.scss])
      expect(project("app/views/a.html").stylesheet_root).to eq(root)
    end

    it "reads them from the path otherwise" do
      Dir.mktmpdir do |elsewhere|
        outside = project(root, cwd: File.realpath(elsewhere))

        expect(outside.stylesheets).to eq(%w[app/assets/stylesheets/common.scss])
        expect(outside.stylesheet_root).to eq(root)
      end
    end

    %w[Gemfile package.json .git].each do |marker|
      it "reads only the project's own when #{marker} marks its root" do
        write "apps/web/#{marker}"
        write "apps/web/css/web.css"
        write "apps/web/views/a.html"

        expect(project("apps/web/views").stylesheets).to eq(%w[css/web.css])
        expect(project(cwd: File.join(root, "apps/web/views")).stylesheets).to eq(%w[css/web.css])
      end
    end

    it "finds them when the project is below a directory it would skip" do
      write "vendor/.worktrees/app/Gemfile"
      write "vendor/.worktrees/app/app.css"

      expect(project("vendor/.worktrees/app").stylesheets).to eq(%w[app.css])
    end

    it "doesn't take the home directory for a project" do
      write "home/.git"
      write "home/other/o.css"
      write "home/site/s.css"
      home, ENV["HOME"] = ENV["HOME"], File.join(root, "home")

      expect(project(cwd: File.join(root, "home/site")).stylesheets).to eq(%w[s.css])
    ensure
      ENV["HOME"] = home
    end

    it "includes Less stylesheets" do
      %w[a.css b.sass c.less].each { |f| write f }

      expect(project.stylesheets).to eq(%w[a.css app/assets/stylesheets/common.scss b.sass c.less])
    end
  end
end
