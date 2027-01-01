# Changelog

## Unreleased

`--to=6` now follows Bootstrap 6.0.0-alpha.2, and was checked against its stylesheet.

### Added

- Classes that Bootstrap 6 removes and `--to=6` didn't report: link colours
  (`link-primary`), text and background colours (`text-white`, `bg-light`,
  `bg-info-subtle`, `text-info-emphasis`), table and list group colours
  (`table-success`), `dropup` and the other dropdown directions, `navbar-collapse`,
  `alert-dismissible`, `ratio`, `form-select-sm`, `spinner-border-sm` and others.

### Fixed

- `table-hover` and `icon-link-hover` are no longer reported. Bootstrap 6 keeps them.
  Your own classes that end in `-hover` aren't reported either.
- `dropdown-menu-end` is replaced by `data-bs-placement` on the toggle. It was listed as
  `menu-end`, which doesn't exist.
- Opacity classes use Bootstrap 6's steps of 10. `link-underline-opacity-75` was listed
  as `underline-opacity-75`, which doesn't exist.

## 0.1.0

First release. `bootstrap-upgrade check` lists Bootstrap 2, 3 and 4 code that changes in
Bootstrap 5, and with `--to=6` Bootstrap 5 code that changes in Bootstrap 6. The rename
tables come from `twitter-bootstrap-rails`.
