# Contributing

twitter-bootstrap-rails is a volunteer effort, and contributions are welcome.
By taking part you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Questions, bugs and features

- **Questions about using the gem:** ask on
  [Stack Overflow](https://stackoverflow.com/questions/tagged/twitter-bootstrap-rails).
  The issue tracker is for bugs and changes to the gem.
- **Bugs:** [open an issue](https://github.com/seyhunak/twitter-bootstrap-rails/issues/new/choose)
  with the bug report template. Output from `rails g bootstrap:doctor --json`
  speeds things up a lot.
- **Features:** open an issue first if the change is large, so we can agree on
  the approach. A feature request needs a pull request with tests before it
  can be merged.
- **Security issues:** don't open an issue. Follow [SECURITY.md](SECURITY.md).

## Setting up

```bash
git clone https://github.com/seyhunak/twitter-bootstrap-rails.git
cd twitter-bootstrap-rails
bundle install            # Ruby version is in .tool-versions
bundle exec rspec         # or: bundle exec rake
```

There's no dummy app. Generator specs run generators against a temp directory,
and helper specs run against bare ActionView.

By default you develop against Rails 8.1. To run the suite against another Rails
line, as CI does:

```bash
RAILS_VERSION=7.2 bundle install
RAILS_VERSION=7.2 bundle exec rspec
```

CI runs Ruby 3.2–4.0 with Rails 8.1, and Rails 8.0, 7.2 and 7.1.

The rename tables behind the doctor live in a second gem, `bootstrap-upgrade/`, with its
own specs. It has to work on Ruby 2.6, so avoid newer syntax and methods there:

```bash
cd bootstrap-upgrade && bundle install && bundle exec rspec
```

CI also tests the generators in real Rails apps. If you change a generator or its
templates, run that too (it takes about a minute once the gems are installed):

```bash
ruby script/app_test.rb                    # Rails 8.1, Propshaft
RAILS_VERSION=7.1 ruby script/app_test.rb  # Sprockets
```

## Making a change

- **Add tests.** Generator specs use the helpers in
  `spec/support/generator_spec_helper.rb` (`run_generator`, `read_destination`
  and friends).
- **Write Bootstrap 5 markup.** `legacy_markup_spec.rb` fails if a template, view
  or helper uses Bootstrap 3 or 4 classes.
- **Don't hardcode Bootstrap versions.** CDN URLs and SRI hashes live in
  `lib/twitter/bootstrap/rails/version.rb`, and a spec rejects `bootstrap@` or
  `sha384-` in templates.
- **Update every template engine.** The `layout` and `themed` generators have
  ERB, Haml and Slim templates, so a markup change usually touches all three.
- **Adding a snippet variant:** add the template under
  `lib/generators/bootstrap/snippets/templates/<category>/`, add it to
  `SnippetCatalog::VARIANTS`, and add a row to the README table.
- **Add a line to `CHANGELOG.md`** under `## Unreleased`.

Building the gem:

```bash
gem build twitter-bootstrap-rails.gemspec   # or: bundle exec rake build
```

`CLAUDE.md` has a fuller tour of the architecture, written for coding agents
but useful for people too.

## Pull requests

Keep each pull request to one change, fill in the template, and make sure CI
passes. Thanks for contributing!
