# bootstrap-upgrade

Lists the Bootstrap code to change before you upgrade to Bootstrap 5 or 6, with the
file, line and replacement. It never edits your files.

It needs Ruby 2.6 or later and nothing else, so it works on old Rails apps and on
projects that don't use Rails.

```text
$ bootstrap-upgrade check

app/views/users/_form.html.haml
  12  data-toggle -> data-bs-toggle
  18  help-block  -> form-text

2 to change, 177 to review (--review to list)
Review: "label" is defined in app/assets/stylesheets/common.scss
```

## Install

```bash
gem install bootstrap-upgrade
```

Don't add it to your `Gemfile`: it doesn't load your app or need its bundle. Apps with
`twitter-bootstrap-rails` 5.7.0 or later already have it, as `bundle exec bootstrap-upgrade`.

## Use

It finds your stylesheets from the nearest directory with a `Gemfile`, `package.json` or
`.git`. If your project has none of those, run it from the project's root:

```bash
bootstrap-upgrade check                 # Bootstrap 2, 3 and 4 code to change for Bootstrap 5
bootstrap-upgrade check --to=6          # Bootstrap 5 code to change for Bootstrap 6
bootstrap-upgrade check app/views       # one directory or file
```

Moving from Bootstrap 3 or 4 to 6? Finish the changes for 5 first. `--to=6` only knows
Bootstrap 5 names.

| Option | Effect |
|---|---|
| `--to=5`, `--to=6` | The version you're upgrading to (default: 5) |
| `--review` | Also list the findings to review |
| `--json` | Print the report as JSON, always including the findings to review |

It reads ERB, Haml, Slim and HTML files, and Ruby files under `views`, `helpers`,
`components` or `inputs`. `--to=6` also reads JavaScript, TypeScript, CSS and Sass. It
skips `vendor`, `node_modules`, `bower_components`, build output, minified files and Bootstrap's own files.

### Change or review

Some Bootstrap names are common words that may be your own. A finding is for review,
not a definite change, when:

- it's a name like `label`, `close` or `panel` and your own stylesheets define that class
- it's `data-target` or `data-parent`, with no Bootstrap attribute such as `data-toggle`
  on the same line

The check reads one line at a time. It doesn't see classes built up in Ruby or
JavaScript, or changes in how a component looks, so test your pages as well.

### In CI

| Exit code | Meaning |
|---|---|
| 0 | Nothing to change. There may be findings to review |
| 1 | At least one change to make |
| 2 | The command was wrong, such as a path that doesn't exist |

```yaml
- uses: ruby/setup-ruby@v1
  with:
    ruby-version: "3.4"
- run: gem install bootstrap-upgrade
- run: bootstrap-upgrade check
```

## Rewriting files

To have the Bootstrap 4 to 5 renames made for you, try
[bootstrap-5-migrate-tool](https://github.com/coliff/bootstrap-5-migrate-tool), then run
this check to see what's left.

## Development

This gem lives in the
[twitter-bootstrap-rails](https://github.com/seyhunak/twitter-bootstrap-rails) repo, which
uses the same rename tables (`lib/bootstrap_upgrade/to5.rb` and `to6.rb`) in
`rails g bootstrap:doctor`.

```bash
cd bootstrap-upgrade
bundle install
bundle exec rspec
```

MIT licensed.
