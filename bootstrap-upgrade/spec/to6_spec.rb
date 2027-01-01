require 'spec_helper'

describe BootstrapUpgrade::To6 do
  def scan(text, extension = ".erb")
    described_class.scan(text, extension)
  end

  def found(text, extension = ".erb")
    scan(text, extension).map { |f| f[:found] }
  end

  def replacements(text, extension = ".erb")
    scan(text, extension).map { |f| f[:replacement] }
  end

  it "reports the line and the replacement" do
    finding = scan(%{<p>ok</p>\n<div class="modal-body">x</div>}).first

    expect(finding).to include(:line => 2, :found => "modal-body", :replacement => "dialog-body")
  end

  it "renames modal, offcanvas and dropdown classes" do
    expect(replacements(%{<div class="offcanvas offcanvas-start dropdown-menu dropdown-item"></div>}))
      .to eq(["drawer on a <dialog> element", "drawer-start", "menu", "menu-item"])
  end

  it "renames components under a breakpoint prefix" do
    expect(replacements(%{<div class="offcanvas-lg"></div>})).to eq(%w[lg:drawer])
  end

  it "moves dropdown alignment and direction to data-bs-placement" do
    expect(replacements(%{<ul class="dropdown-menu-end dropdown-menu-md-end dropdown-menu-xxl-start"></ul>}))
      .to eq([%{nothing (data-bs-placement="bottom-end" on the toggle)},
              %{nothing (data-bs-placement="md:bottom-end" on the toggle)},
              %{nothing (data-bs-placement="2xl:bottom-start" on the toggle)}])
    expect(replacements(%{<div class="dropup dropend"></div>}))
      .to eq([%{nothing (data-bs-placement="top" on the toggle)}, %{nothing (data-bs-placement="end" on the toggle)}])
  end

  it "moves breakpoints to a prefix" do
    expect(replacements(%{<div class="col-md-6 d-lg-none p-sm-3 offset-xxl-2 sticky-md-top"></div>}))
      .to eq(%w[md:col-6 lg:d-none sm:p-3 2xl:offset-2 md:sticky-top])
  end

  it "moves breakpoint suffixes to a prefix" do
    expect(replacements(%{<nav class="navbar navbar-expand-lg"><div class="container-xxl table-responsive-sm"></div></nav>}))
      .to eq(%w[lg:navbar-expand 2xl:container sm:table-responsive])
  end

  it "moves hover and print states to a prefix" do
    expect(replacements(%{<a class="opacity-50-hover link-offset-2-hover d-print-none"></a>}))
      .to eq(%w[hover:opacity-50 hover:underline-offset-2 print:d-none])
  end

  it "leaves names that only end in -hover alone" do
    expect(found(%{<table class="table table-hover icon-link-hover my-card-hover"></table>})).to be_empty
  end

  it "maps opacities to steps of ten" do
    expect(replacements(%{<a class="link-opacity-50 link-opacity-10-hover link-underline-opacity-100"></a>}))
      .to eq(%w[link-50 hover:link-10 underline-opacity-100])
    expect(replacements(%{<a class="link-underline-opacity-75-hover bg-opacity-25 text-opacity-75"></a>}))
      .to eq(["hover:underline-opacity-70 or hover:underline-opacity-80", "bg-opacity-20 or bg-opacity-30",
              "fg-opacity-70 or fg-opacity-80"])
    expect(replacements(%{<a class="link-underline-opacity-0"></a>})).to eq(%w[text-decoration-none])
    expect(replacements(%{<a class="link-underline-opacity-0-hover"></a>})).to eq(["your own hover style"])
    expect(found(%{<div class="bg-opacity-50 border-opacity-10"></div>})).to be_empty
  end

  it "replaces link colours" do
    expect(replacements(%{<a class="link-primary link-danger link-light link-dark link-body-emphasis link-underline"></a>}))
      .to eq(["theme-primary", "theme-danger", "fg-white", "fg-black", "theme-inverse (or fg-body for no hover colour)",
              "nothing (remove it)"])
  end

  it "replaces text and background colours" do
    expect(replacements(%{<p class="text-white text-black-50 text-body text-body-secondary text-reset text-info-emphasis"></p>}))
      .to eq(["fg-white", "fg-black fg-opacity-50", "fg-body", "fg-secondary", "fg-reset", "fg-emphasis-info"])
    expect(replacements(%{<p class="bg-body-tertiary bg-body-secondary bg-success-subtle border-danger-subtle"></p>}))
      .to eq(%w[bg-1 bg-2 bg-subtle-success border-subtle-danger])
    expect(replacements(%{<p class="bg-light bg-dark"></p>}))
      .to eq(["bg-1 or bg-2 (bg-white for a fixed light surface)", %{bg-black, or data-bs-theme="dark" with bg-body}])
  end

  it "replaces colour variants of tables and list groups" do
    expect(replacements(%{<tr class="table-success"></tr><li class="list-group-item-warning"></li>}))
      .to eq(%w[theme-success theme-warning])
    expect(replacements(%{<thead class="table-dark"></thead>}).first).to start_with("a neutral surface")
  end

  it "finds other removed component classes" do
    expect(replacements(%{<div class="ratio ratio-16x9 spinner-border-sm form-select-lg modal-dialog-scrollable"></div>}))
      .to eq(["nothing (ratio-16x9 and the others work alone)", "spinner-sm", "form-control-lg", "dialog-scrollable"])
    expect(found(%{<div class="alert-dismissible collapse navbar-collapse modal-dialog-centered dropdown-menu-dark"></div>}))
      .to eq(%w[alert-dismissible navbar-collapse modal-dialog-centered dropdown-menu-dark])
  end

  it "replaces colour variants with theme classes" do
    expect(replacements(%{<a class="btn btn-primary btn-outline-danger alert-info text-muted text-success"></a>}))
      .to eq(["btn-solid theme-primary", "btn-outline theme-danger", "alert theme-info", "fg-secondary", "fg-success"])
  end

  it "maps font sizes to the t-shirt scale" do
    expect(replacements(%{<p class="fs-1 fs-6"></p>})).to eq(%w[fs-4xl fs-md])
  end

  it "finds renamed toggle values in HTML and Ruby" do
    expect(replacements(%{<button data-bs-toggle="modal" data-bs-dismiss='offcanvas'></button>}))
      .to eq([%{data-bs-toggle="dialog"}, %{data-bs-dismiss="drawer"}])
    expect(replacements(%{<%= link_to "x", "#", data: { bs_toggle: "dropdown" } %>}))
      .to eq([%{data-bs-toggle="menu"}])
    expect(replacements(%{<%= button_tag "x", data: { "bs-dismiss" => "modal" } %>}))
      .to eq([%{data-bs-dismiss="dialog"}])
  end

  it "finds carousel autoplay" do
    expect(found(%{<div class="carousel" data-bs-ride="carousel"></div>})).to eq(%w[data-bs-ride])
  end

  it "finds Sass and JavaScript that changed" do
    expect(found(%{@import "bootstrap/scss/bootstrap";}, ".scss")).to eq([%{@import "bootstrap}])
    expect(found("new bootstrap.Modal(el, { popperConfig: {} })", ".js")).to eq(%w[bootstrap.Modal popperConfig])
    expect(found("color: rgba(var(--bs-primary-rgb), .5);", ".css")).to eq(%w[--bs-primary-rgb])
  end

  it "only reads class names in markup and Ruby files" do
    expect(found(%{const html = '<div class="modal-body">'}, ".js")).to be_empty
  end

  it "finds class shorthand in Haml and Slim" do
    expect(found("%button.btn.btn-primary Save", ".haml")).to eq(%w[btn-primary])
    expect(found(".modal-dialog\n  .modal-content", ".slim")).to eq(%w[modal-dialog modal-content])
  end

  it "leaves Bootstrap 6 markup alone" do
    v6 = %{<dialog class="dialog"><div class="dialog-body md:col-6 btn-solid theme-primary fg-secondary fs-4xl"></div></dialog>}

    expect(found(v6)).to be_empty
    expect(found(%{<button data-bs-toggle="dialog"></button>})).to be_empty
  end

  it "matches whole class names only" do
    expect(found(%{<div class="my-modal modal-bodywork"></div>})).to be_empty
  end

  it "has an example for every pattern, for the agent guide" do
    expect(described_class::CLASS_PATTERNS.map(&:last)).to all(match(/ becomes? /))
  end

  it "marks only names that are in the tables as common words" do
    expect(described_class::COMMON_WORDS)
      .to match_array(%w[lead clearfix ratio])
    expect(described_class::COMMON_WORDS).to all(satisfy { |w| described_class.replacement_for(w) })
  end
end
