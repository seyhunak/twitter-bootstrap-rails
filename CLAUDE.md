# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A Rails engine gem that vendors Bootstrap and exposes it through `rails g bootstrap:*` generators, plus a few view helpers. Most of the gem is generators and their templates. It has no dummy app: specs run generators against a temp directory and helpers against bare ActionView, and `script/app_test.rb` creates a throwaway Rails app.

The gem version (`VERSION`) and the Bootstrap version (`BOOTSTRAP_VERSION`) are independent. Both live in `lib/twitter/bootstrap/rails/version.rb`.

## Commands

```bash
bundle install                                          # Ruby version pinned in .tool-versions
bundle exec rspec                                       # full suite (`bundle exec rake` does the same)
RAILS_VERSION=8.0 bundle install && bundle exec rspec   # against another Rails line, as CI does
bundle exec rspec spec/lib/generators/layout_generator_spec.rb      # one file
bundle exec rspec spec/lib/generators/layout_generator_spec.rb:42   # one example
bundle exec guard                                       # watch mode
ruby script/app_test.rb                                 # generators in a real Rails app (RAILS_VERSION=7.1 for Sprockets)
(cd bootstrap-upgrade && bundle install && bundle exec rspec)       # the bootstrap-upgrade gem, which has its own suite
```

`.bundle/config` sets `BUNDLE_PATH: vendor/bundle` (it overrides a `BUNDLE_PATH` env var). Gems are stored per Ruby ABI, so if `bundle exec` can't find gems or reports missing extensions, run `bundle install` under the active Ruby.

`Gemfile.lock` is gitignored, so dependency versions float between machines. The `Gemfile` pins `railties` and `actionpack` to the patched 8.1 line (`>= 8.1.4.1`) for development, unless `RAILS_VERSION` (e.g. `8.0`) selects another line. The gemspec range (`>= 7.1, < 9.0`) is what gem users get, and it does not exclude vulnerable Rails versions.

CI (`.github/workflows/ci.yml`) runs the specs on Ruby 3.2–4.0 with Rails 8.1, and on Rails 8.0, 7.2 and 7.1. Its `app` job runs `script/app_test.rb` on Rails 8.1 and 7.1, and its `upgrade` job tests and installs `bootstrap-upgrade` on Ruby 2.6–4.0. Keep that matrix in step with the gemspec range and the versions the README says are tested.

`rake` runs the specs. `rake build` builds the gem into `pkg/`, or use `gem build twitter-bootstrap-rails.gemspec`.

## Architecture

Two namespaces:

- `Twitter::Bootstrap::Rails` (`lib/twitter/bootstrap/rails/`): runtime code, including the engine, version constants, and config. Inside it `Rails` means this module, so write `::Rails` for the framework.
- `Bootstrap::Generators` (`lib/generators/bootstrap/<name>/<name>_generator.rb`): generators. Rails finds them by that path convention.

### Single source of truth for Bootstrap versions

`BOOTSTRAP_CDN` in `version.rb` holds every CDN URL and SRI hash. `CdnTags` (`lib/generators/bootstrap/cdn_tags.rb`) renders them for the `layout`, `starter`, and `cdn` generators. `no_hardcoded_versions_spec.rb` fails if any template contains `bootstrap@` or `sha384-`.

`BOOTSTRAP_NEXT_CDN` holds the Bootstrap 6 prerelease tags for `bootstrap:cdn --bootstrap=6`. Its SRI hashes are sha384 of the files jsDelivr serves.

To bump Bootstrap, edit `version.rb` and re-vendor the dist files, including `bootstrap.esm.min.js`. The same spec checks each file's banner against `BOOTSTRAP_VERSION` (and `popper.esm.js` against `POPPER_VERSION`):

- `vendor/assets/stylesheets/twitter/bootstrap/bootstrap.min.css`
- `vendor/assets/javascripts/twitter/bootstrap/bootstrap.bundle.min.js`
- `app/assets/stylesheets/twitter-bootstrap-static/bootstrap.css`
- `app/assets/javascripts/twitter/bootstrap/bootstrap.min.js`

### Asset modes and pipelines

These two settings combine, and `install` and `layout` have to agree on them:

- **Mode (`static`, `cdn`, `importmap` or `nes`):** `bootstrap:install cdn|importmap` and `bootstrap:nes` write an initializer setting `Twitter::Bootstrap::Rails.asset_mode`. `bootstrap:layout` reads it as its default, and `--cdn` / `--no-cdn` override it. The doctor reads the recorded mode from that initializer.
  - `importmap` vendors the stylesheet and copies `vendor/assets/javascripts/twitter/bootstrap/{bootstrap.esm.min.js,popper.esm.js}` into the app's `vendor/javascript/twitter/bootstrap/`, then pins them. `popper.esm.js` is Popper's official UMD build plus ES module exports, because Popper has no single-file ES module. Rebuild it the same way when bumping Popper. Don't execute downloaded code to find its exports: read them from the package's `dist/esm` source.
  - `nes` is HeroDevs Bootstrap NES 4.6 (`BOOTSTRAP_NES` in `version.rb`). It is paid and only on a private npm registry, so nothing is vendored: `bootstrap:nes` edits `package.json` and `.npmrc` (token from `${HERODEVS_NES_TOKEN}`, never a literal). In NES mode the doctor swaps the asset checks for `nes_package` / `nes_registry`, skips `legacy_markup` (Bootstrap 4 markup is correct there), and generators that include `Bootstrap5Markup` warn. Never print the `.npmrc` token value.
- **Layouts on importmap apps:** whenever `config/importmap.rb` exists, the layout templates must emit `javascript_importmap_tags`, or regenerating a layout drops Turbo and Stimulus.
- **Pipeline (`config.rb`):** detected at generate time from `defined?(::Propshaft)` / `defined?(::Sprockets)`. Under Sprockets, `install` adds `require` directives to the manifests, except that on importmap apps it must not create `app/assets/javascripts/application.js`: Sprockets would serve it instead of `app/javascript/application.js`. There the layout links the bundle by name (`HostJavascript#link_bundle_by_name?`). Propshaft has no directives, so `install` only copies the files and the `layout` template must link them by name (`stylesheet_arguments`, `javascript_arguments`).

### Kinds of template

- **Snippet templates** (`snippets/templates/<category>/<variant>.html.erb`) are copied verbatim with `copy_file`, and their content comes from the Bootstrap docs.
- **`layout` templates** go through `template`, so they are evaluated at generate time: `<%= %>` runs in the generator and `<%%= %>` is emitted into the host app. `layout` has ERB, Haml, and Slim versions, as do the `themed` templates, so a markup change usually applies to all three.

- **`devise` templates** are runtime ERB copied by `bootstrap:devise`, where only the `devise/shared` path changes for a scope. They follow Devise's own views, so keep form URLs, hidden fields, module checks and autocomplete values the same as upstream. Text goes through `t` with devise-i18n's full key and Devise's English as the default. `script/app_test/devise_probe.rb` tests them in a real app.

### Snippet generators

`SnippetBase` (`snippets/snippet_base.rb`) holds all behaviour. Each subclass only declares `snippet_category "..."`. `SnippetCatalog` is the registry: `GENERATORS` maps generator name to docs category, and `VARIANTS` lists each category's variants in docs-page order. The first variant is the default.

- **Adding a variant:** add the template and a catalog entry, and update the README table.
- **Adding a category:** also add `<name>/<name>_generator.rb`. `generator_spec_helper.rb` requires generators from `GENERATORS`, and a catalog spec pins the exact list of categories.

`snippet_generators_spec.rb` keeps the catalog and templates in sync. The `:icons` and `:images` flags must match the markup (`xlink:href="#"`, docs-site image names), every referenced icon must exist in `icons/_bootstrap_icons.html.erb`, and docs-page chrome such as `b-example-divider` must be stripped.

### Agent support

These commands read the same sources as the rest of the gem, so nothing is duplicated:

- `LegacyMarkup` is an alias for `BootstrapUpgrade::To5` (`bootstrap-upgrade/lib/bootstrap_upgrade/to5.rb`), which holds the tables of old Bootstrap markup and the scanner. `legacy_markup_spec.rb` fails if any shipped template, view or helper contains an entry, so new markup has to be Bootstrap 5.
- `Doctor` (`lib/twitter/bootstrap/rails/doctor.rb`) reads a host app's files and returns a report. `bootstrap:doctor` is a generator rather than a rake task because rake rejects flags like `--json`. It exits 1 on any `error` check, so reserve `error` for things that are certainly broken.
- `bootstrap:agent` renders `agent/templates/guide.md.erb` from `Doctor#facts`, `SnippetCatalog` and `LegacyMarkup`. It must never prompt: an agent running it would hang. The guide lists old markup through the tables, not as literals, because the scan covers that template too.

- `V6Migration` is an alias for `BootstrapUpgrade::To6` (`to6.rb` beside it), which holds the Bootstrap 5 to 6 rename tables, mirroring the upstream `bootstrap-v5-v6-migration` skill. It reuses `To5.class_names` for tokenizing. Unlike `LegacyMarkup` it is not enforced on the gem's templates: the gem ships Bootstrap 5, so its own markup is meant to match. `bootstrap:doctor --v6` uses it, and its `v6_migration` check only ever warns.

### The bootstrap-upgrade gem

`bootstrap-upgrade/` is a second gem with its own version, specs, changelog and `bootstrap-upgrade-v*` tags. `bootstrap-upgrade check` scans any project, so it must run on Ruby 2.6 with no runtime dependencies and no Rails. This gem depends on it, so publish it first when a release needs both. `Classifier` marks a finding `review` instead of `change` when it may be the project's own code. A new table entry that is an ordinary word also goes in `COMMON_WORDS`. The doctor uses only the tables, not the classifier.

`--json` output must stay parseable on its own, so don't print anything else on that path.

The upstream skills `bootstrap-v5-v6-migration` and `bootstrap-v4-v6-migration` are installed under `.claude/skills/` and pinned in `skills-lock.json`. Use them when the gem itself moves to Bootstrap 6, and update `V6Migration` when the v5-v6 skill's renames change. They are outside the gemspec globs, so they aren't packaged. The other `twbs/bootstrap` skills (install, bundlers, component authoring) all target Bootstrap 6 and would mislead work on this Bootstrap 5 gem, so they are deliberately not installed.

To refresh them, re-run `npx skills add twbs/bootstrap --skill <name> --agent claude-code --copy -y`. Don't use `npx skills update -p -y`: it ignores `--agent` and copies each skill into a dot-directory for every agent it knows (about 50 of them) in the repo root.

### Helpers

`engine.rb` loads helpers by explicit `require_relative` and registers them from a hardcoded list, so a new helper in `app/helpers/` must be added there. `FormErrorsHelper` is included into `FormBuilder` and `Breadcrumbs` into `ActionController::Base`. Breadcrumbs only aliases the unprefixed `add_breadcrumb` when `BreadcrumbsOnRails` is absent, and the `add_bootstrap_breadcrumb` name always works.

## Testing

Generator specs use `spec/support/generator_spec_helper.rb`:

- `run_generator(klass, args)` runs against a temp destination and returns the captured output. It passes `:debug => true` so specs can assert on raised `Thor::Error`s.
- `write_destination` / `read_destination` / `destination_exist?` work with files in that destination.
- `stub_rails_application` stands in for `Rails.application`, which `layout` reads for the app name and template engine.
- Set `Twitter::Bootstrap::Rails.asset_pipeline = :propshaft` to test Propshaft paths. An `after` hook resets it and `asset_mode`.

Generators must resolve host-app paths against `destination_root`, not the working directory (see `exists_in_app?` in `install_generator.rb`).

Specs mock with rspec-mocks (`allow`, `expect(...).to receive`). `I18n.t` takes keyword arguments, so expectations on it need `with(name, **options)`.

`script/app_test.rb` creates an app with `rails new`, runs the generators in every asset mode and template engine, and has `script/app_test/probe.rb` load the assets and submit the forms. `devise_probe.rb` then does the same for the Devise views. Specs only check generated text, so add a check to the probe when a generator's output has to work in a browser or on the server.

## Packaging

The gemspec globs only `vendor/assets/**/*`, on purpose: `vendor/**/*` would package `vendor/bundle` into the gem.

`CHANGELOG.md` is the terse per-change log and `RELEASES.md` holds the long release notes. `CONTRIBUTING.md` requires feature requests to come with a patch that includes tests.
