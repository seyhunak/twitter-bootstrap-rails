require 'spec_helper'
require 'generators/bootstrap/partial/partial_generator'

describe Bootstrap::Generators::PartialGenerator do
  it "writes the navbar by default" do
    run_generator(described_class)

    expect(read_destination("app/views/shared/_navbar.html.erb")).to include("navbar-brand")
  end

  described_class::PARTIALS.each do |name|
    it "writes #{name}" do
      run_generator(described_class, [name])

      expect(destination_exist?("app/views/shared/_#{name}.html.erb")).to be true
    end
  end

  it "lists every template it ships" do
    shipped = Dir[File.join(described_class.source_root, "_*.html.erb")].map { |f| File.basename(f)[/\A_(.+)\.html\.erb\z/, 1] }

    expect(described_class::PARTIALS).to match_array(shipped)
  end

  it "writes ERB on a Haml app, where there is no Haml template" do
    stub_rails_application(:haml)
    run_generator(described_class, %w[navbar])

    expect(destination_exist?("app/views/shared/_navbar.html.erb")).to be true
  end

  it "rejects an unknown partial and says what is available" do
    expect { run_generator(described_class, %w[carousel]) }
      .to raise_error(Rails::Generators::Error, /"carousel".*navbar, navbar-devise, login/)
  end
end
