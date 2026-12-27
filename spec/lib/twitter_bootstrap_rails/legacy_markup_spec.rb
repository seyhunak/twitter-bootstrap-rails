require 'spec_helper'
require 'twitter/bootstrap/rails/legacy_markup'

describe Twitter::Bootstrap::Rails::LegacyMarkup do
  # The gem can't tell agents off for markup it ships itself.
  it "finds nothing in the markup this gem ships" do
    root = File.expand_path("../../..", __dir__)
    files = Dir[File.join(root, "lib/generators/**/templates/**/*"), File.join(root, "app/views/**/*"), File.join(root, "app/helpers/**/*")]
            .select { |f| File.file?(f) }

    offenders = files.flat_map do |file|
      described_class.scan(File.read(file), File.extname(file))
                     .map { |f| "#{file.sub("#{root}/", '')}:#{f[:line]} #{f[:found]}" }
    end

    expect(offenders).to eq([])
  end
end
