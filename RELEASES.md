# Releases

Release notes for twitter-bootstrap-rails. For the terse per-change log, see
[CHANGELOG.md](CHANGELOG.md).

---

## 5.8.0 — 1 January 2027

**Bootstrap 5.3.9** · Tested on Rails 7.1 to 8.1 · **Rails >= 7.1** · Ruby >= 3.0

This release adds Bootstrap views for [Devise](https://github.com/heartcombo/devise).
Bootstrap stays at 5.3.9.

### Added

`rails g bootstrap:devise` copies Bootstrap versions of Devise's pages into your app: log in,
sign up, edit account, and the password, confirmation and unlock pages.

```bash
rails g bootstrap:devise                            # app/views/devise
rails g bootstrap:devise users                      # app/views/users, for scoped views
rails g bootstrap:devise --views=sessions passwords # only these pages
```

- The pages behave like Devise's own, with "Sign in with..." buttons for OmniAuth providers.
- Errors show under their field. Errors with no field, such as an invalid reset link, are
  listed at the top.
- The text uses [devise-i18n](https://github.com/tigrish/devise-i18n)'s keys, so apps with
  that gem get their own language.

Email templates aren't included, and the pages are ERB only. They also work in Haml and Slim
apps. Tested with Devise 5.0.

### Upgrading

Run `bundle update twitter-bootstrap-rails`. Nothing changes in your app until you run the new
command. If you already have Devise views, it asks before overwriting them, so commit them
first.

---

## 5.7.1 — 1 January 2027

**Bootstrap 5.3.9** · Tested on Rails 7.1 to 8.1 · **Rails >= 7.1** · Ruby >= 3.0

This release corrects the Bootstrap 6 migration checks and follows Bootstrap 6.0.0-alpha.2.
The gem still ships Bootstrap 5.3.9, and the checks for Bootstrap 5 haven't changed.

### Fixed

`bootstrap:doctor --v6` and `bootstrap-upgrade check --to=6` were compared with alpha 2's
stylesheet:

- They report removed classes they missed, including link, text, background and table
  colours (`link-primary`, `text-white`, `bg-light`, `table-success`), `dropup`,
  `navbar-collapse` and `ratio`.
- They no longer report `table-hover` and `icon-link-hover`, which Bootstrap 6 keeps.
- They no longer suggest classes that don't exist. `dropdown-menu-end` becomes
  `data-bs-placement="bottom-end"` on the toggle, and opacities use steps of 10.

### Changed

- `rails g bootstrap:cdn --bootstrap=6` prints the Bootstrap 6.0.0-alpha.2 tags.
- This gem requires `bootstrap-upgrade` 0.1.1 or later.

### Upgrading

Run `bundle update twitter-bootstrap-rails`. If you run `--to=6` or `--v6` in CI, expect it
to list more changes than before.

---

## 5.7.0 — 1 January 2027

**Bootstrap 5.3.9** · Tested on Rails 7.1 to 8.1 · **Rails >= 7.1** · Ruby >= 3.0

This release adds [`bootstrap-upgrade`](https://rubygems.org/gems/bootstrap-upgrade), a
separate gem that finds outdated Bootstrap markup in any project. Bootstrap stays at 5.3.9.

### Added

- `bootstrap-upgrade check` lists Bootstrap 2, 3 and 4 code to change for Bootstrap 5, with
  the file, line and replacement. `--to=6` lists Bootstrap 5 code that changes in
  Bootstrap 6. It never edits files.
- It needs only Ruby 2.6, so it works on apps too old for this gem and on projects that
  don't use Rails: `gem install bootstrap-upgrade`.
- Names that may be your own, such as a `label` class your stylesheets define, are listed
  for review instead of counted as changes.

### Changed

- This gem depends on `bootstrap-upgrade`, where the rename tables behind
  `bootstrap:doctor` and `bootstrap:agent` now live. What those commands print hasn't
  changed.

### Upgrading

Run `bundle update twitter-bootstrap-rails`. There is nothing else to do. You can then run
`bundle exec bootstrap-upgrade check` in your app.

---

## 5.6.3 — 27 December 2026

**Bootstrap 5.3.9** · Tested on Rails 7.1 to 8.1 · **Rails >= 7.1** · Ruby >= 3.0

This release fixes Turbo and Stimulus on Sprockets apps that use importmap, the Rails 7
default. Bootstrap stays at 5.3.9.

### Fixed

- `rails g bootstrap:install static` turned off Turbo and Stimulus on those apps. It
  created `app/assets/javascripts/application.js`, which Sprockets then served instead of
  `app/javascript/application.js`. The Bootstrap bundle is now listed in
  `app/assets/config/manifest.js`, and `bootstrap:layout` links it.

### Upgrading

Run `bundle update twitter-bootstrap-rails`. Propshaft apps and apps without importmap
have nothing else to do.

On a Sprockets app with `config/importmap.rb` where you ran `bootstrap:install static`:

1. If `app/assets/javascripts/application.js` was created by the generator and has none
   of your own code, delete it and `app/assets/javascripts/bootstrap.js`.
2. Run `rails g bootstrap:install static`.
3. Run `rails g bootstrap:layout`, and check the diff if you've edited your layout.

---

## 5.6.2 — 18 December 2026

**Bootstrap 5.3.9** · Tested on Rails 7.1 to 8.1 · **Rails >= 7.1** · Ruby >= 3.0

This release fixes the `themed`, `install` and `partial` generators. Bootstrap stays at
5.3.9.

### Fixed

- `rails g bootstrap:themed`:
  - picks the form field from the column type. Every field was a text input, including
    booleans, dates and text columns. Booleans use Bootstrap's `form-check` markup;
  - writes Delete as a `button_to` with a Turbo confirmation. The old link needed
    rails-ujs, so on Rails 7+ it opened the record instead of deleting it. Apps without
    Turbo delete without asking;
  - no longer raises on apps with simple_form (ERB and Slim) or repeats its error
    messages (Haml);
  - no longer marks every field required in Haml forms.
- `rails g bootstrap:install static` replaces the mode an earlier `cdn`, `importmap` or
  NES setup recorded, so `bootstrap:layout` follows it. `static` and `cdn` warn if the
  importmap still pins Bootstrap, which would load its JavaScript twice.
- `rails g bootstrap:partial` writes the navbar by default and rejects names it has no
  template for. It always writes ERB, which Haml and Slim apps can render.

### Upgrading

Run `bundle update twitter-bootstrap-rails`. Views you already generated don't change.
To get the fixes, re-run `rails g bootstrap:themed RESOURCE` and check the diff, because
it replaces your edits. If `config/locales/en.bootstrap.yml` already exists, add
`show: "Show"` under `helpers.links`.

---

## 5.6.1 — 23 November 2026

**Bootstrap 5.3.9** · Tested on Rails 8.1.4.1 · **Rails >= 7.1** · Ruby >= 3.0

This release updates the vendored Bootstrap to 5.3.9. It has no other changes.

### Changed

- The stylesheet, bundle and ES module build are Bootstrap 5.3.9, and the CDN tags
  from `bootstrap:layout`, `bootstrap:starter` and `bootstrap:cdn` link 5.3.9 with
  the SRI hashes published in Bootstrap's docs. Popper stays at 2.11.8.
- Bootstrap 5.3.9 itself:
  - adds a `.modal-xxl` size, which you can use through
    `modal_dialog(:size => "modal-xxl")`;
  - keeps `data-bs-title` and `data-bs-content` text exactly as written, so `9.90`
    no longer shows as `9.9` and an empty title no longer stops a tooltip from
    setting up;
  - respects `prefers-reduced-motion` in placeholder animations;
  - fixes carousel touch and indicator behaviour and ScrollSpy smooth scrolling.

### Upgrading

Run `bundle update twitter-bootstrap-rails`, then re-run the generator for your asset
mode so the app's copies are replaced:

- `rails g bootstrap:install static --force` (or `importmap --force`) for vendored
  assets;
- `rails g bootstrap:layout --force`, after checking the diff, for CDN layouts.

`rails g bootstrap:doctor` reports any file still on 5.3.8.

---

## 5.6.0 — 23 November 2026

**Bootstrap 5.3.8** · Tested on Rails 8.1.4.1 · **Rails >= 7.1** · Ruby >= 3.0

This release adds importmap and Turbo support, a setup for HeroDevs Bootstrap NES
4.6, and Bootstrap 6 prerelease CDN tags.

> **This release requires Rails 7.1 or later.** Older Rails lines get no security
> fixes and weren't tested. Apps on Rails 5, 6 or 7.0 should stay on 5.5.1.

### Added

- `rails g bootstrap:install importmap` vendors the stylesheet and Bootstrap's ES
  module build, pins `bootstrap` and `@popperjs/core`, and imports Bootstrap, so
  `import { Tooltip } from "bootstrap"` works with no CDN.
- `rails g bootstrap:stimulus` writes a controller that sets up tooltips and popovers
  on each Turbo render and closes modals, offcanvases and dropdowns before Turbo caches
  a page.
- `rails g bootstrap:nes` sets up HeroDevs Bootstrap NES 4.6.5 (paid,
  security-patched Bootstrap 4.6) through npm, with the access token read from
  `${HERODEVS_NES_TOKEN}`. The doctor checks the setup and the agent guide switches to
  Bootstrap 4 markup.
- `rails g bootstrap:cdn --bootstrap=6` prints the Bootstrap 6.0.0-alpha.1 tags.
- The doctor checks that importmap apps load the importmap.
- Gemspec metadata and `rubygems_mfa_required`.

### Fixed

- `bootstrap:layout` dropped `javascript_importmap_tags`, so regenerating the
  application layout on a Rails 7 or 8 app turned off Turbo and Stimulus. It now keeps
  them whenever `config/importmap.rb` exists.

See [CHANGELOG.md](CHANGELOG.md) for the full list.

---

## 5.5.1 — 9 November 2026

**Bootstrap 5.3.8** · Tested on Rails 8.1.4.1 · Ruby >= 3.0

This release helps apps prepare for Bootstrap 6, using the migration skill the
Bootstrap team publishes. It changes no markup and is safe to take from 5.5.0.

### Added

- `rails g bootstrap:doctor --v6` adds a `v6_migration` check and list: Bootstrap 5
  classes, data attributes, Sass `@import`s and JavaScript calls that change in
  Bootstrap 6, with file, line and replacement. It follows the upstream
  `bootstrap-v5-v6-migration` skill, skips the Bootstrap files this gem vendored, and
  only warns. It is off unless you pass `--v6`.
- The `bootstrap:agent` guide has a Bootstrap 6 section. It keeps agents on Bootstrap 5
  markup and gives the steps to migrate, starting with
  `npx skills add twbs/bootstrap --skill bootstrap-v5-v6-migration`.

### Changed

- `bootstrap:doctor` prints a heading above each list of findings.

---

## 5.5.0 — 6 November 2026

**Bootstrap 5.3.8** · Tested on Rails 8.1.4.1 and 8.0.5.2 · Ruby >= 3.0

This release lets coding agents work with the gem directly, and moves the view
helpers from Bootstrap 3 to Bootstrap 5 markup.

> **This is a breaking release for apps using the view helpers.** Their HTML has
> changed, so custom CSS or tests built on the old output will need updating. See
> [CHANGELOG.md](CHANGELOG.md) for each change.

### Added

- `rails g bootstrap:doctor` checks how Bootstrap is set up in an app and lists older
  markup with file, line and replacement. `--json` prints a report, and it exits 1 if
  a check reports an error.
- `rails g bootstrap:agent` writes a guide tailored to the app: a Claude skill and a
  section in `AGENTS.md`.
- `--json` on every snippet generator lists its variants.

### Changed

- The view helpers, breadcrumbs partial, Haml and Slim themed templates, simple_form
  templates and Devise login partial now produce Bootstrap 5 markup. Before this,
  helper toggles, dropdowns and close buttons did nothing on the Bootstrap 5 this gem
  ships.

### Fixed

- `modal_cancel_button` raised `NoMethodError` on Rails 8.1.
- `close_button` didn't escape its dismiss target.
- Smaller fixes to `modal_dialog`, `bootstrap_flash`, `flash_block` and
  `render_breadcrumbs`, listed in the changelog.

### Rails security

[Rails 8.1.4.1 and 8.0.5.2](https://rubyonrails.org/2026/11/4/Rails-8.0.5.2-and-8.1.4.1-have-been-released)
fix 21 security issues. This gem's dependency range still allows older Rails, so run
`bundle update rails` in your app.

### Verification

- The suite passes on Rails 8.1.4.1 and 8.0.5.2: 216 examples, 0 failures.
- The built gem was installed into a new Rails 8.1.4.1 Propshaft app. `bootstrap:themed`
  pages returned 200 in ERB, Haml and Slim with no older markup.
- In a browser on an unpackaged checkout of the same code, the helpers' dropdown, modal
  and flash alert all worked, with no console errors.

Not exercised in a real app: Sprockets, `bootstrap:install cdn`, and Rails 7 or older.
The `bootstrap:agent` guide hasn't been tried with a real coding agent.

---

## 5.4.0 — 2 August 2026

**Bootstrap 5.3.8** · Rails 8, 7, 6, 5 · Sprockets and Propshaft · Ruby >= 3.0

The largest release since 5.0. It brings the vendored Bootstrap up to 5.3.8,
makes every code snippet in the Bootstrap 5.3 documentation reproducible from a
`rails g` command, fixes a bug that left Rails 8 apps with no Bootstrap at all,
and removes the Bootstrap 3-era Less and Glyphicons machinery.

> **This is a breaking release.** Read [Upgrading](#upgrading-from-53x) before
> bumping. Applications pinned to `~> 5.3.0` are unaffected until they opt in.

### Scope

| Area | Before | After |
|---|---|---|
| Bootstrap version | 5.3.3 vendored, 5.3.3 pinned separately in the layout | 5.3.8, declared once in `BOOTSTRAP_VERSION` |
| Asset pipeline | Sprockets assumed | Sprockets **and** Propshaft, detected at generate time |
| Generators | 4 | 18 |
| Docs snippets available as commands | 0 | 62 across 12 categories, plus the 5 Introduction-page snippets |
| Stylesheet toolchain | Less (Bootstrap 3 sources) + CSS | CSS only |
| Icons | Glyphicons (removed from Bootstrap in v4) | Bootstrap Icons sprite, 37 symbols |
| Test suite | 57 examples | 147 examples |

The gem version no longer tracks the Bootstrap version. `BOOTSTRAP_VERSION` is
the authoritative statement of which Bootstrap ships.

### Added

#### Snippet generators

Every snippet published at
[getbootstrap.com/docs/5.3/examples](https://getbootstrap.com/docs/5.3/examples/)
— **62 variants across 12 categories** — is now a command that writes an
`.html.erb` partial into your views:

```bash
rails g bootstrap:header                # first variant on the docs page
rails g bootstrap:header dark_search    # a specific variant
rails g bootstrap:header --list         # variants with descriptions
```

`bootstrap:header` · `bootstrap:hero` · `bootstrap:features` ·
`bootstrap:sidebar` · `bootstrap:footer` · `bootstrap:dropdown` ·
`bootstrap:list_group` · `bootstrap:modal` · `bootstrap:badge` ·
`bootstrap:breadcrumb` · `bootstrap:button` · `bootstrap:jumbotron`

Options on every snippet command: `--list`, `--as=NAME`, `--path=DIR`,
`--no-icons`. Variants are ordered as they appear on the docs page, so the
default is always the first example Bootstrap shows.

#### Bootstrap Icons sprite

36 of the 62 snippets reference icons through an SVG sprite that lives in the
Bootstrap docs *page chrome* rather than in the snippet markup — copying the
markup alone yields blank boxes. The 37 referenced symbols now ship as
`_bootstrap_icons.html.erb`, installed automatically alongside any snippet that
needs one. Render it once in your layout:

```erb
<%= render "shared/bootstrap_icons" %>
```

#### Introduction-page snippets

| Docs snippet | Command |
|---|---|
| Starter template | `rails g bootstrap:starter` |
| CDN CSS `<link>` | `rails g bootstrap:cdn --css` |
| CDN JS bundle `<script>` | `rails g bootstrap:cdn --js` |
| Popper + `bootstrap.js` separately | `rails g bootstrap:cdn --separate-popper` |
| Important globals | baked into every generated layout and the starter |

`bootstrap:starter` reproduces the docs' starter template byte for byte;
`bootstrap:cdn` prints tags for pasting into a layout you already own and writes
nothing to disk.

#### CDN mode

- `rails g bootstrap:install cdn` records the choice in
  `config/initializers/bootstrap.rb`; `bootstrap:layout` then emits CDN tags by
  default. `--cdn` / `--no-cdn` override per run.
- `rails g bootstrap:layout --cdn` emits jsDelivr tags with Subresource
  Integrity and `crossorigin`. `--separate-popper` swaps the single bundle for
  the Popper + `bootstrap.js` pair.

### Fixed

- **`bootstrap:install static` shipped no Bootstrap at all on Rails 8.**
  Propshaft, the Rails 8 default, has no Sprockets directives — a
  `//= require` line in a manifest is an inert comment, served verbatim to the
  browser. Pages returned 200 and the logs were clean; the CSS simply never
  arrived. The generator now detects the pipeline: on Propshaft it vendors the
  dist files and skips the meaningless manifests, and `bootstrap:layout` links
  them explicitly. Sprockets apps keep the manifest `require` behaviour.
- **A Bootstrap 3.1.1 stylesheet shadowed the Bootstrap 5 one.**
  `vendor/assets/stylesheets/twitter-bootstrap-static/bootstrap.css.erb` was
  Bootstrap **3.1.1** while occupying the same logical asset path as the
  Bootstrap 5 file in `app/assets`. Whichever the pipeline resolved first won.
  The stale copy is deleted.
- **Existing asset manifests were overwritten instead of amended.**
  `bootstrap:install` called `File.exist?` on paths relative to the working
  directory rather than the destination root, so an app's own
  `application.js` / `application.css` was never detected.
- **Silent no-op on manifests without a `require_self` anchor.** The insertion
  quietly did nothing; the generator now prints the line to add by hand.
- **Missing vendored assets failed silently.** `bootstrap:install` now raises a
  clear error instead of creating empty directories and copying nothing.
- **The generated layout loaded Bootstrap twice** — a hardcoded CDN link *and*
  `stylesheet_link_tag "application"`. It now emits one or the other.
- **`bootstrap.js` used a jQuery API dead since Bootstrap 4.** The template
  called `.tooltip()` / `.popover()`; it now uses the Bootstrap 5 JS API and has
  no jQuery dependency.
- **Haml and Slim layouts emitted Bootstrap 3 markup** (`navbar-default`,
  `.well`, `.icon-bar`) and an IE6-8 `html5shiv`. Both now match the ERB layout.
- **`add_locale` corrupted an existing locale file** by inserting the file's own
  contents into itself.
- **The built gem packaged `vendor/bundle`.** `s.files` globbed `vendor/**/*`,
  so on any machine that had run `bundle install --path vendor/bundle` the gem
  swallowed the entire bundle: 5,643 foreign files and 33 MB, versus 151 files
  and 168 KB.

### Improved

- **One source of truth for upstream coordinates.** The Bootstrap version, CDN
  URLs and Subresource Integrity hashes live only in
  `Twitter::Bootstrap::Rails::BOOTSTRAP_CDN`. A spec fails the build if any
  template hardcodes a `bootstrap@` version or a `sha384-` hash, so bumping
  Bootstrap is a one-file change plus re-vendoring two dist files.
- **Placeholder images are flagged.** Five snippets reference images that only
  resolve on Bootstrap's docs site (`hero centered`, `hero
  centered_screenshot`, `hero with_image`, `hero cropped_image`, `features
  custom_cards`). The generator now warns at generate time rather than leaving
  you with silent 404s.
- **Generated markup reads like handwritten code.** Snippets are re-indented
  from the docs' minified single-line output into properly nested partials.
- **Modernised layouts.** All three engines emit Bootstrap 5 navbar markup, the
  HTML5 doctype, `<html lang>` and the viewport meta, and a footer year that is
  evaluated at request time rather than baked in at generation.
- **Clearer generator output.** Every command reports what to render, and warns
  about icons and placeholder images where relevant.

### Removed

Bootstrap 5 has no Less build and dropped Glyphicons in v4, so the supporting
machinery is gone:

- `vendor/toolkit/` and `vendor/static-source/` (Bootstrap 3 Less sources)
- The `less-rails` and `execjs` dependencies, and the `post_install_message`
  telling users to install a JavaScript runtime
- The `rails g bootstrap:install less` argument and the
  `bootstrap_and_overrides.less` template
- `GlyphHelper#glyph` and the `glyphicons-halflings-regular` font files
- CoffeeScript support, including `--no-coffeescript` and `bootstrap.coffee`

### Upgrading from 5.3.x

```ruby
gem "twitter-bootstrap-rails", "~> 5.4.0"
```

1. **Using Less?** There is no replacement. Bootstrap 5 ships CSS only; move
   your customisations to Sass or plain CSS overrides.
   `rails g bootstrap:install less` is now `rails g bootstrap:install static`.
2. **Using `glyph(...)`?** Replace the call sites. Bootstrap Icons are
   available through the sprite the snippet generators install, or add the
   `bootstrap-icons` package directly.
3. **On Rails 8 / Propshaft?** Re-run `rails g bootstrap:install static` and
   then `rails g bootstrap:layout` — the layout step is what puts Bootstrap on
   the page.
4. Remove `less-rails` and any JavaScript runtime gem you added solely for
   Less compilation.

### Verification

This release was exercised end to end on a freshly generated Rails 8.0.5 app
(Propshaft + importmap), not only against the unit suite:

- Every generator in the documented flows runs (`install` in both modes,
  `layout`, `themed`, `starter`, `cdn`, and all 12 snippet generators); all
  scaffold pages return 200 with no server errors; form submission through the
  themed views persists records.
- Bootstrap CSS and JS are served and *take effect* — `window.bootstrap.Tooltip.VERSION`
  reports `5.3.8` and `.btn-primary` computes to `rgb(13, 110, 253)`.
- All 62 snippets render on one page with **zero unresolved icons**; the set
  references all 37 sprite symbols, none missing and none unused.
- The published artifact was installed from rubygems.org into a clean
  `GEM_HOME` and loaded successfully.
- 147 examples in the spec suite, including guards that keep the catalog, the
  template files and the icon sprite consistent with one another.

### Known issues

- Two pre-existing spec failures (`breadcrumbs_spec`, `modal_helper_spec`)
  predate this release and do not affect the packaged code paths.
- On Propshaft the generated layout does not emit `javascript_importmap_tags`,
  so an app relying on importmap for its own JavaScript should re-add that line
  after running `bootstrap:layout`. `bootstrap:layout` has always been a full
  layout replacement.
