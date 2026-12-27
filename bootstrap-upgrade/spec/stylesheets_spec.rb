require 'spec_helper'

describe BootstrapUpgrade::Stylesheets do
  def defining(css, file = "common.scss")
    write file, css
    described_class.new(root, [file]).defining("label")
  end

  {
    "a class" => ".label { color: red }",
    "a class inside a longer selector" => "form .label.req {",
    "a class after a URL on the same line" => "a { background: url(http://x.test/a.png) } .label {}"
  }.each do |description, css|
    it "finds #{description}" do
      expect(defining(css)).to eq("common.scss")
    end
  end

  {
    "longer names" => ".label-big {} .my-label {}",
    "a block comment" => "/* .label {} */",
    "a block comment over several lines" => "/*\n .label {}\n*/",
    "a line comment" => "// .rating .label {",
    "a class it only extends" => ".tag { @extend .label; }"
  }.each do |description, css|
    it "ignores #{description}" do
      expect(defining(css)).to be_nil
    end
  end

  it "treats // as text in plain CSS, which has no line comments" do
    expect(defining("// .label {}", "common.css")).to eq("common.css")
  end

  it "names the first file that defines the class" do
    write "b.css", ".label {}"
    write "a.css", ".label {}"

    expect(described_class.new(root, %w[a.css b.css]).defining("label")).to eq("a.css")
  end

  it "ignores a stylesheet it can't read" do
    write "b.css", ".label {}"

    expect(described_class.new(root, %w[gone.css b.css]).defining("label")).to eq("b.css")
  end
end
