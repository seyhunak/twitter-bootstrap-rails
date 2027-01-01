require 'spec_helper'
require 'json'
require 'open3'
require 'rbconfig'

# Runs the real executable outside the bundle, as a user would. --disable-gems also
# proves that it needs nothing but Ruby.
describe "bootstrap-upgrade" do
  gem_root = File.expand_path("..", __dir__)
  executable = [RbConfig.ruby, "--disable-gems", "-I", File.join(gem_root, "lib"), File.join(gem_root, "exe/bootstrap-upgrade")]

  # Without this, bundle exec loads Bundler into the child process too.
  define_method(:command) { [{ "RUBYOPT" => nil, "RUBYLIB" => nil }, *executable] }

  def run_cli(*args, env: {})
    out, err, status = Open3.capture3(command.first.merge(env), *command.drop(1), *args, :chdir => root)
    [out.force_encoding("UTF-8"), err.force_encoding("UTF-8"), status.exitstatus]
  end

  def json(*args, **options)
    JSON.parse(run_cli("check", "--json", *args, **options).first)
  end

  # Fat Free CRM's case: its own .label class next to real Bootstrap 3 markup.
  context "with a class of the project's own" do
    before do
      write "app/assets/stylesheets/common.scss", ".label { font-weight: bold }"
      write "app/views/users/_form.html.haml", ".label= t(:email)\n%span.help-block Hint\n"
    end

    it "lists changes, counts reviews and exits 1" do
      out, err, code = run_cli("check", ".")

      expect(out).to match(%r{^app/views/users/_form\.html\.haml\n\s+2\s+help-block\s+-> form-text$})
      expect(out).not_to match(/label\s+->/)
      expect(out).to include("1 to change, 1 to review (--review to list)")
      expect(out).to include('Review: "label" is defined in app/assets/stylesheets/common.scss')
      expect(err).to eq("")
      expect(code).to eq(1)
    end

    it "lists reviews with --review" do
      out, = run_cli("check", "--review")

      expect(out).to match(%r{^To review:\n\napp/views/users/_form\.html\.haml\n\s+1\s+label\s+-> badge$})
      expect(out).to match(/^1 to change, 1 to review$/)
    end

    it "prints the documented JSON" do
      expect(json).to eq(
        "schema" => 1, "version" => BootstrapUpgrade::VERSION, "to" => 5,
        "summary" => { "files" => 1, "change" => 1, "review" => 1 },
        "findings" => [
          { "file" => "app/views/users/_form.html.haml", "line" => 1, "found" => "label", "replacement" => "badge",
            "kind" => "review", "reason" => '"label" is defined in app/assets/stylesheets/common.scss' },
          { "file" => "app/views/users/_form.html.haml", "line" => 2, "found" => "help-block",
            "replacement" => "form-text", "kind" => "change" }
        ]
      )
    end

    it "still finds the project's stylesheets when given a directory below them" do
      expect(json("app/views")["findings"].map { |f| f.values_at("file", "kind") })
        .to eq([%w[users/_form.html.haml review], %w[users/_form.html.haml change]])
    end

    it "shows a file as it was given" do
      out, _err, code = run_cli("check", "./app/views/users/_form.html.haml")

      expect(out).to match(%r{^\./app/views/users/_form\.html\.haml$})
      expect(code).to eq(1)
    end

    it "exits 0 when everything left is for review" do
      write "app/views/users/_form.html.haml", ".label= t(:email)"

      out, _err, code = run_cli("check")
      expect(out).to include("0 to change, 1 to review")
      expect(code).to eq(0)
    end

    it "changes no files" do
      contents = -> { Dir[File.join(root, "**/*")].select { |f| File.file?(f) }.map { |f| [f, File.binread(f)] } }

      expect { run_cli("check"); run_cli("check", "--to=6", "--json") }.not_to(change { contents.call })
    end
  end

  it "checks for Bootstrap 6 only when asked" do
    write "a.html", %{<a class="btn btn-primary">x</a>}

    out, _err, code = run_cli("check", "--to=6")
    expect(out).to match(/btn-primary\s+-> btn-solid theme-primary$/)
    expect(code).to eq(1)
    expect(run_cli("check", "--to=5").last).to eq(0)
  end

  it "says so when nothing is outdated" do
    %w[a.html b.html c.html].each { |f| write f, "<p>ok</p>" }

    expect(run_cli("check")).to eq(["No outdated Bootstrap code found in 3 files.\n", "", 0])
  end

  it "says so when there is nothing to check" do
    FileUtils.mkdir_p(File.join(root, "empty"))

    expect(run_cli("check", "empty")).to eq(["No files to check in empty.\n", "", 0])
    expect(json("empty")["summary"]).to eq("files" => 0, "change" => 0, "review" => 0)
  end

  it "sorts findings by file, then line" do
    write "b.html", %{<a class="btn-xs">\n<a class="btn-xs">}
    write "a.html", %{<a class="btn-xs">}

    expect(json["findings"].map { |f| f.values_at("file", "line") }).to eq([["a.html", 1], ["b.html", 1], ["b.html", 2]])
  end

  [%w[check --to=4], %w[check --nope], %w[fix], [], %w[check a b], %w[check gone], %w[check gone --json]].each do |args|
    it "exits 2 with a message for `#{args.join(' ')}`" do
      out, err, code = run_cli(*args)

      expect(out).to eq("")
      expect(err).to match(/\S/)
      expect(err).not_to include(".rb:")
      expect(code).to eq(2)
    end
  end

  it "prints its version" do
    expect(run_cli("--version")).to eq(["#{BootstrapUpgrade::VERSION}\n", "", 0])
  end

  it "prints help that covers every option" do
    out, err, code = run_cli("--help")

    expect(out).to include("bootstrap-upgrade check [PATH]", "--to", "--review", "--json", "--version", "--help")
    expect([err, code]).to eq(["", 0])
  end

  it "skips a file it can't read and reports the rest" do
    skip "root can read everything" if Process.uid.zero?
    File.chmod(0o000, write("a.html", %{<a class="btn-xs">}))
    write "b.html", %{<a class="btn-xs">}

    out, err, code = run_cli("check", "--json")
    expect(JSON.parse(out)["summary"]).to eq("files" => 1, "change" => 1, "review" => 0)
    expect(err).to match(/\ASkipped a\.html: .+\n\z/)
    expect(code).to eq(1)
  end

  it "handles UTF-8 contents and file names in a C locale" do
    write "ü.scss", "/* é */ a { color: rgba(var(--bs-primary-rgb), .5) }"
    env = { "LC_ALL" => "C", "LANG" => "C" }

    expect(json("--to=6", :env => env)["findings"].first).to include("file" => "ü.scss", "found" => "--bs-primary-rgb")
    out, err, code = run_cli("check", "--to=6", :env => env)
    expect(out).to include("ü.scss", "--bs-primary-rgb")
    expect([err, code]).to eq(["", 1])
  end

  it "handles a project directory with a UTF-8 name in a C locale" do
    write "projé/app/views/ü.html", %{<a class="btn-xs">}
    write "projé/app/assets/é.css", ".label {}"
    env = { "LC_ALL" => "C", "LANG" => "C" }

    out, err, code = run_cli("check", "projé", "--json", :env => env)
    expect(JSON.parse(out)["findings"].map { |f| f["file"] }).to eq(%w[app/views/ü.html])
    expect([err, code]).to eq(["", 1])
  end

  it "stops quietly when its output is closed early" do
    write "a.html", %{<a class="btn-xs">\n} * 5_000
    reader, writer = IO.pipe
    err_reader, err_writer = IO.pipe
    pid = Process.spawn(*command, "check", :chdir => root, :out => writer, :err => err_writer)
    [writer, err_writer, reader].each(&:close)
    _, status = Process.wait2(pid)

    expect([err_reader.read, status.exitstatus]).to eq(["", 1])
  end
end
