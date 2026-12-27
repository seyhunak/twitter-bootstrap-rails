require 'spec_helper'

describe BootstrapUpgrade::Classifier do
  def classify(found, line: "", css: "", table: BootstrapUpgrade::To5)
    write "common.scss", css
    stylesheets = BootstrapUpgrade::Stylesheets.new(root, %w[common.scss])
    finding = { :line => 1, :found => found, :replacement => "x" }
    described_class.new(table, stylesheets).classify(finding, line)
  end

  it "reviews a common word the project's CSS defines" do
    expect(classify("label", css: ".label {}"))
      .to include(:kind => "review", :reason => '"label" is defined in common.scss')
  end

  it "uses the common words of the table it was given" do
    expect(classify("lead", css: ".lead {}", table: BootstrapUpgrade::To6)).to include(:kind => "review")
    expect(classify("lead", css: ".lead {}")).to include(:kind => "change")
  end

  it "changes a common word the project's CSS doesn't define" do
    expect(classify("label", css: "")).to eq(:line => 1, :found => "label", :replacement => "x", :kind => "change")
  end

  it "changes a distinctive name even if the project's CSS overrides it" do
    expect(classify("btn-default", css: ".btn-default {}")).to include(:kind => "change")
  end

  it "reviews data-target and data-parent with no Bootstrap trigger on the line" do
    expect(classify("data-target", line: %{<a data-target="x">}))
      .to include(:kind => "review", :reason => '"data-target" has no Bootstrap attribute such as data-toggle on its line')
    expect(classify("data-parent", line: %{<a data-parent="x">})).to include(:kind => "review")
  end

  %w[data-toggle data-slide data-slide-to data-ride data-spy].each do |trigger|
    it "changes data-target next to #{trigger}" do
      expect(classify("data-target", line: %{<a #{trigger}="x" data-target="#m">})).to include(:kind => "change")
    end
  end

  it "follows the same rule in Ruby hashes" do
    expect(classify("data-target", line: 'data: { toggle: "modal", target: "#m" }')).to include(:kind => "change")
    expect(classify("data-target", line: 'data: { target: "x" }')).to include(:kind => "review")
  end

  it "changes other data attributes on their own" do
    expect(classify("data-toggle", line: %{<a data-toggle="modal">})).to include(:kind => "change")
  end
end
