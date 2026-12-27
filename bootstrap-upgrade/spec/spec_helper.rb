require 'bootstrap_upgrade'
require 'fileutils'
require 'tmpdir'

module ProjectFixture
  attr_reader :root

  def write(relative, content = "")
    path = File.join(root, relative)
    FileUtils.mkdir_p(File.dirname(path))
    File.binwrite(path, content)
    path
  end
end

RSpec.configure do |config|
  config.include ProjectFixture

  config.around do |example|
    # realpath because macOS's temp directory is behind a symlink.
    Dir.mktmpdir { |dir| @root = File.realpath(dir); example.run }
  end
end
