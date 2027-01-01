## Unreleased

### Added

- `bootstrap:devise` writes Bootstrap 5 versions of Devise's pages, for every model or for
  one (`bootstrap:devise users`), or only some of them (`--views=sessions passwords`).

## 5.7.1

### Changed

- `bootstrap:cdn --bootstrap=6` prints the Bootstrap 6.0.0-alpha.2 tags.

### Fixed

- `bootstrap:doctor --v6` reports removed classes it missed, such as `link-primary`,
  `text-white` and `bg-light`, and no longer reports `table-hover`. The fixes are in
  `bootstrap-upgrade` 0.1.1, which this gem now requires.

## 5.7.0

### Added

- `bootstrap-upgrade`, a separate gem in this repo that finds outdated Bootstrap markup in
  any project. It needs only Ruby 2.6, so it works on apps too old for this gem. The rename
  tables behind `bootstrap:doctor` and `bootstrap:agent` moved there, and this gem now
  depends on it. Their output hasn't changed.

### Documentation

- The README says that security support for Rails 8.0 has ended.

## 5.6.3

### Fixed

- `bootstrap:install static` no longer turns off Turbo and Stimulus on Sprockets apps
  that use importmap, the Rails 7 default. It created
  `app/assets/javascripts/application.js`, which Sprockets then served instead of
  `app/javascript/application.js`. The bundle is now listed in
  `app/assets/config/manifest.js` and linked by the layout. If an earlier version
  created that file in your app and you don't use it, delete it along with
  `app/assets/javascripts/bootstrap.js`, then re-run `bootstrap:install static` and
  `bootstrap:layout`.

### Project

- CI creates real Rails 8.1 (Propshaft) and 7.1 (Sprockets) apps, runs the generators in
  each asset mode and template engine, loads the assets and submits the forms. Run it
  with `ruby script/app_test.rb`.

## 5.6.2

### Fixed

- `bootstrap:themed` writes the right field for each column type. Every field was a
  `text_field`, including booleans, dates and text columns. Booleans now use
  Bootstrap's `form-check` markup. The Haml form no longer marks every field required.
- `bootstrap:themed` writes Delete as a `button_to` with `turbo_confirm`. The old link
  needed rails-ujs, so on Rails 7+ it opened the record instead of deleting it.
- `bootstrap:themed` forms no longer raise on apps with simple_form (ERB and Slim), and
  no longer repeat the error messages that simple_form already shows (Haml).
- `bootstrap:install static` replaces the mode recorded by an earlier `cdn`,
  `importmap` or NES setup, so `bootstrap:layout` follows it. `static` and `cdn` warn if
  `config/importmap.rb` still pins Bootstrap, which would load its JavaScript twice.
- `bootstrap:partial` writes the navbar by default and rejects names it has no template
  for. Its old default and the advertised `carousel` didn't exist. It always writes ERB,
  so it works on Haml and Slim apps. The navbar shows "App" when the page has no title.
- `en.bootstrap.yml` has the `helpers.links.show` text that the themed index uses.

### Project

- Added a `LICENSE` file (MIT, as the gemspec already declared) and ship it in the gem.
- Added GitHub Actions CI, which runs the specs on Ruby 3.2–4.0 with Rails 8.1 and on
  Rails 8.0, 7.2 and 7.1. `RAILS_VERSION` in the `Gemfile` selects the Rails line.
  Dependabot now also updates the workflow's actions.
- `SECURITY.md` lists the supported versions and says how to report a vulnerability
  privately.
- `rake` runs the specs. Removed the `bundle` and `build_static_stylesheets` tasks,
  left over from the Less toolchain, which deleted the static stylesheets and any
  `*.gem` in the repo root.
- `CONTRIBUTING.md` covers setup, running the specs against other Rails lines, and
  the conventions the specs enforce. Added `CODE_OF_CONDUCT.md` (Contributor
  Covenant 2.1), a pull request template, and an issue chooser that sends questions
  to Stack Overflow and vulnerabilities to private reporting.
- The bug report template asks for `rails g bootstrap:doctor --json` and the
  gem, Rails, Ruby, pipeline and mode instead of browser and phone details.
- The gem's `changelog_uri` points to the `main` branch.
- Stopped tracking `telemetry-id`, `osc/` and `docs/superpowers/`, which were local
  files. `CONTRIBUTORS.md` links to GitHub's contributor graph.

### Documentation

- README: "Upgrading to 5.6.1" explains how to move an app's copies to Bootstrap
  5.3.9 and the change to tooltip and popover titles from data attributes.
- `.gitignore` lists `*.gem` once instead of twice.
- Corrected the 5.6.1 notes, which described Bootstrap 5.3.9's tooltip and popover
  fix as escaping HTML. It stops numeric-looking text from being converted.

## 5.6.1

### Changed

- **Bootstrap 5.3.9.** Re-vendored the stylesheet, bundle and ES module build, and
  updated the CDN tags and SRI hashes (`layout`, `starter`, `cdn`). Popper stays at
  2.11.8. 5.3.9 adds `.modal-xxl`, which works through
  `modal_dialog(:size => "modal-xxl")`, and keeps `data-bs-title` and
  `data-bs-content` text as written (`9.90` no longer becomes `9.9`).

## 5.6.0

### Added

- **`rails g bootstrap:install importmap`.** Vendors the stylesheet and Bootstrap's ES
  module build, pins `bootstrap` and `@popperjs/core` in `config/importmap.rb`, and
  imports Bootstrap from `app/javascript/application.js`. Popper's official UMD build
  is wrapped with ES module exports, because Popper ships no single-file ES module.
- **`rails g bootstrap:stimulus`** writes a Stimulus controller that sets up tooltips
  and popovers on each Turbo render, disposes of them afterwards, and closes modals,
  offcanvases and dropdowns before Turbo caches a page.
- **`rails g bootstrap:nes`** sets up HeroDevs Bootstrap NES 4.6.5 (paid,
  security-patched Bootstrap 4.6) through npm. It adds the aliased package and an
  override to `package.json`, and the registry to `.npmrc` with the token read from
  `${HERODEVS_NES_TOKEN}`. The doctor gets `nes_package` and `nes_registry` checks
  and skips the legacy-markup scan. The agent guide tells agents to write Bootstrap 4
  markup, and the Bootstrap 5 generators warn.
- **`rails g bootstrap:cdn --bootstrap=6`** prints the Bootstrap 6.0.0-alpha.1 tags,
  with the bundle as an ES module. The doctor names a Bootstrap 6 prerelease and
  points at `--v6`.
- The doctor has an `importmap_tags` check.
- The upstream `bootstrap-v4-v6-migration` skill is installed in this repository
  next to `bootstrap-v5-v6-migration`.
- Gemspec metadata (changelog, source, bug tracker, documentation, funding), and
  `rubygems_mfa_required`.
- A feature-request issue template and Dependabot for Bundler.

### Changed

- **Requires Rails 7.1 or later** (was 5.0). Older lines get no security fixes and
  weren't tested.
- `bootstrap:layout` keeps `javascript_importmap_tags` on apps with
  `config/importmap.rb`. Regenerating the application layout used to drop it, which
  turned off Turbo and Stimulus.
- `CONTRIBUTERS.md` is now `CONTRIBUTORS.md`.

### Removed

- `WARP.md` and `.travis.yml`, which described the pre-5.4 toolchain.
- The unused `minitest`, `mocha`, `turn` and `coveralls` development gems.

## 5.5.1

### Added

- **Bootstrap 6 migration support.** `rails g bootstrap:doctor --v6` adds a
  `v6_migration` check and list: Bootstrap 5 classes, data attributes, Sass
  `@import`s and JavaScript calls that change in Bootstrap 6, with file, line and
  replacement. It follows the upstream `bootstrap-v5-v6-migration` skill from
  `twbs/bootstrap`, scans views, helpers, components, `app/javascript` and
  stylesheets, skips the Bootstrap files this gem vendored, and only warns.
- The `bootstrap:agent` guide has a Bootstrap 6 section. It tells agents not to write
  Bootstrap 6 markup on the Bootstrap 5 this gem ships, and gives the steps to migrate:
  install the upstream skill with
  `npx skills add twbs/bootstrap --skill bootstrap-v5-v6-migration`, run
  `bootstrap:doctor --v6 --json`, and switch assets before markup.
- The upstream migration skill is installed in this repository
  (`.claude/skills/bootstrap-v5-v6-migration`, pinned in `skills-lock.json`) for work
  on the gem itself. It is not packaged into the gem.

### Changed

- `bootstrap:doctor` prints a heading above each list of findings.

## 5.5.0

### Added

- **`rails g bootstrap:doctor`** checks how Bootstrap is set up in an app: whether
  layouts load its CSS and JS, stale versions, an unrendered icon sprite, leftover
  placeholder images, and markup from older Bootstrap versions with file and line.
  `--json` prints a machine-readable report. It writes nothing and exits 1 if a
  check reports an error.
- **`rails g bootstrap:agent`** writes a guide for coding agents, tailored to the
  app: a Claude skill and a section in `AGENTS.md`. It keeps the rest of `AGENTS.md`
  and replaces its own section when run again.
- **`--json`** on every snippet generator lists the variants as JSON.

### Changed

- **View helpers now produce Bootstrap 5 markup.** They were still producing
  Bootstrap 3 markup, so toggles, dropdowns and close buttons did nothing on the
  Bootstrap 5 this gem ships. This changes their HTML, so custom CSS or tests that
  rely on the old output need updating:
  - `nav_bar` and the menu helpers use `navbar-expand`, `nav-item` and `nav-link`.
    `:inverse` uses `data-bs-theme="dark"`, and `:static` no longer adds a class.
  - `menu_item` puts `active` on the link rather than the `li`.
  - `drop_down_submenu` renders a labelled group, because Bootstrap 5 has no nested
    dropdowns.
  - `menu_text` renders a `span`.
  - `badge` and `tag_label` render `badge text-bg-*`, defaulting to `secondary`.
  - `modal_toggle` and `modal_cancel_button` use `btn-secondary`, and the modal title
    is an `h5`.
  - `error_span` defaults to `invalid-feedback d-block` inside `has-validation`.
  - `render_breadcrumbs` renders `nav > ol.breadcrumb`. The divider is set through
    `--bs-breadcrumb-divider`, so `:divider_class` no longer applies.
- The Haml and Slim themed templates, the simple_form templates and the Devise login
  partial now use Bootstrap 5 markup too.

### Fixed

- `modal_cancel_button` raised `NoMethodError` on Rails 8.1.
- `modal_dialog` ignored `:size`.
- `close_button` didn't escape its dismiss target.
- `bootstrap_flash` dropped the `:class` option after the first message.
- `flash_block` used `alert-notice` and `alert-alert`, which don't exist.
- `render_breadcrumbs` ignored its default options, so the last crumb wasn't styled
  as active.

## 5.4.0

Bootstrap **5.3.8**. The gem version no longer tracks the Bootstrap version;
`Twitter::Bootstrap::Rails::BOOTSTRAP_VERSION` is the authoritative statement of
which Bootstrap ships.

### Breaking changes

- **Less is gone.** The `rails g bootstrap:install less` argument, the
  `bootstrap_and_overrides.less` template, the Bootstrap 3 Less sources under
  `vendor/toolkit` and `vendor/static-source`, and the `less-rails` and `execjs`
  dependencies have all been removed. Bootstrap 5 has no Less build.
- **Glyphicons are gone.** `GlyphHelper#glyph` and the
  `glyphicons-halflings-regular` font files have been removed. Bootstrap dropped
  Glyphicons in v4; the helper emitted markup for icons that no longer resolve.
- **CoffeeScript support removed**, along with the `--no-coffeescript` option and
  the `bootstrap.coffee` template.
- `rails g bootstrap:install` now takes `static` (default) or `cdn`.

### Fixed

- `vendor/assets/stylesheets/twitter-bootstrap-static/bootstrap.css.erb` was
  **Bootstrap 3.1.1** while occupying the same logical asset path as the
  Bootstrap 5 file in `app/assets`. Whichever the asset pipeline resolved first
  won. The stale Bootstrap 3 copy has been deleted.
- `bootstrap:install` checked `File.exist?` on paths relative to the working
  directory rather than the destination root, so an app's existing
  `application.js` / `application.css` were never detected and were overwritten
  with the gem's template instead of having a require line inserted.
- `bootstrap:install` now raises a clear error when a vendored dist file is
  missing from the gem, instead of creating empty directories and copying nothing.
- **`bootstrap:install static` shipped no Bootstrap at all on Rails 8.** Propshaft
  (the Rails 8 default) has no Sprockets directives — a `//= require` line in a
  manifest is an inert comment, served verbatim to the browser. The documented
  default flow produced a completely unstyled app. `bootstrap:install` now detects
  the pipeline: on Propshaft it vendors the dist files and skips the meaningless
  manifests, and `bootstrap:layout` links them explicitly with
  `stylesheet_link_tag "twitter/bootstrap/bootstrap.min"` /
  `javascript_include_tag "twitter/bootstrap/bootstrap.bundle.min"`. Sprockets
  apps keep the manifest `require` behaviour.
- On Sprockets apps whose `application.css` has no `require_self` directive to
  anchor to, the require insertion silently did nothing. The generator now
  prints the line to add by hand.
- `add_locale` re-inserted the locale file's own contents into itself when
  `config/locales/en.bootstrap.yml` already existed.
- The generated layout loaded Bootstrap twice — a hardcoded CDN link *and*
  `stylesheet_link_tag "application"`. It now emits one or the other.
- The `bootstrap.js` template called jQuery `.tooltip()` / `.popover()`, which
  has not worked since Bootstrap 4. It now uses the Bootstrap 5 JS API.
- The Haml and Slim layouts still emitted Bootstrap 3 markup (`navbar-default`,
  `.well`, `.icon-bar`) and an IE6-8 html5shiv. Both now match the ERB layout.

### Added

- **Snippet generators.** Every snippet published at
  [getbootstrap.com/docs/5.3/examples](https://getbootstrap.com/docs/5.3/examples/)
  — 62 variants across 12 categories — is now a command that writes an `.html.erb`
  partial: `bootstrap:header`, `bootstrap:hero`, `bootstrap:features`,
  `bootstrap:sidebar`, `bootstrap:footer`, `bootstrap:dropdown`,
  `bootstrap:list_group`, `bootstrap:modal`, `bootstrap:badge`,
  `bootstrap:breadcrumb`, `bootstrap:button`, and `bootstrap:jumbotron`.
  Each takes a variant name (`rails g bootstrap:header dark_search`), defaults to
  the first variant on the docs page, and supports `--list`, `--as`, `--path`,
  and `--no-icons`. Variant order matches the docs page order.
- Snippets that reference placeholder images from the Bootstrap docs site (which
  404 in a generated app) now warn at generate time instead of failing silently.
- The Bootstrap Icons sprite used by 36 of those snippets ships as
  `_bootstrap_icons.html.erb`, installed automatically alongside any snippet that
  needs it. Render it once in your layout.
- `rails g bootstrap:starter` — writes the starter template from the Bootstrap
  docs to `public/bootstrap-starter.html` (`--path` to override).
- `rails g bootstrap:cdn` — prints the CDN tags for pasting into your own layout.
  `--css`, `--js`, `--separate-popper`.
- `rails g bootstrap:layout --cdn` — link Bootstrap from jsDelivr with Subresource
  Integrity instead of the asset pipeline. `--separate-popper` emits the Popper +
  `bootstrap.js` pair instead of the bundle.
- `rails g bootstrap:install cdn` — records CDN mode in
  `config/initializers/bootstrap.rb`, which `bootstrap:layout` then defaults to.

<ul>
  <li>Version 5.3.1 - Documentation and packaging updates only; no library code changes since 5.3.0</li>
  <li>Version 5.3.0 - Bootstrap 5.3 assets, new generators, static asset fixes, requires Ruby >= 3.0, less-rails ~> 4.0</li>
  <li>Version 5.1.0 - Added Rails 8 compatibility</li>
  <li>Version 5.0.0 - Current version</li>
  <li>Version 0.0.5 deprecated</li>
  <li>Asset files updated to latest and removed version numbers</li>
  <li>Implemented Less::Rails Railtie to use with LESS</li>
  <li>Fixed railtie to only initialize Less when installed</li>
  <li>New branch for the static version of Bootstrap (w/o Less) - check static branch</li>
  <li>Added path to support heroku deploy</li>
  <li>Rake precompile issue fixed</li>
  <li>Updated asset files to 1.4.0</li>
  <li>Updated dependency less-rails (now requires 2.1.0)</li>
  <li>Added generators</li>
  <li>Fixed generators</li>
  <li>Fixed class name conflicts from (bootstrap.js.coffee)</li>
  <li>Fixed jquery-rails gem version dependency</li>
  <li>Updated asset files</li>
  <li>Added new generators (install, layout and themed)</li>
  <li>Compatibility to Rails 3.2</li>
  <li>Transitioning to 2.0</li>
  <li>Released gem v.2.0rc0</li>
  <li>Added Haml and Slim support</li>
  <li>Added Responsive layout support</li>
  <li>Fixes and release 2.0.0</li>
  <li>Updated to v2.0.1, versioned v2.0.1.0</li>
  <li>Released gem v.2.0.3</li>
  <li>Released gem v.2.0.4</li>
  <li>Released gem v.2.0.5</li>
  <li>Added SimpleForm support</li>
  <li>Added FontAwesome support</li>
  <li>Released gem v.2.0.6</li>
  <li>Released gem v.2.0.7</li>
  <li>Released gem v.2.0.8</li>
  <li>Released gem v.2.0.9 (Bootstrap 2.0.4 and FontAwesome 2.0 support)</li>
  <li>Released gem v.2.1.0 (JRuby support)</li>
  <li>Released gem v.2.1.1 (minor fixes)</li>
  <li>Flash block message helper added</li>
  <li>Released gem v.2.1.2 (minor fixes and updated to Twitter Bootstrap 2.1.0)</li>
  <li>Released gem v.2.1.3 (minor fixes and updated to Twitter Bootstrap 2.1.1)</li>
  <li>Released gem v.2.1.4 (minor fixes)</li>
  <li>Released gem v.2.1.5 (minor fixes, install generator detects JavaScript template engine, updated to Twitter Bootstrap 2.2.1)</li>
  <li>Released gem v.2.1.6 (minor fixes)</li>
  <li>Added static stylesheets support</li>
  <li>Released gem v.2.1.8 and updated to Twitter Bootstrap 2.2.2</li>
  <li>Released gem v.2.1.9</li>
  <li>Released gem v.2.2.0 (Font Awesome 3)</li>
  <li>Released gem v.2.2.1 (minor fixes and updates)</li>
  <li>Released gem v.2.2.2 (Bootstrap 2.3.0)</li>
  <li>Released gem v.2.2.3 (Minor fixes)</li>
  <li>Released gem v.2.2.4 (Minor fixes)</li>
  <li>Released gem v.2.2.5 (Bootstrap 2.3.1)</li>
  <li>Released gem v.2.2.6</li>
  <li>Released gem v.2.2.7 (Fixes)</li>
  <li>Releases gem v.2.2.8</li>
  <li>Releases gem v.3.2.1</li>
  <li>Releases gem v.3.2.2</li>
  <li>Dropped FontAwesome support, see #889</li>
  <li>Releases gem v.4.0.0> (master changes)<li>
</ul>
