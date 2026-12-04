# Security Policy

## Supported versions

Security fixes go into the latest minor release only. Upgrade to it to get them.

| Version | Supported |
| ------- | --------- |
| 5.6.x   | Yes       |
| < 5.6   | No        |

This gem vendors Bootstrap and depends on Rails, so vulnerabilities in either
of them are fixed upstream. The gem's own releases bump the vendored Bootstrap
when needed. For Rails, upgrade your app to a patched release: this gem allows
any Rails from 7.1 up and won't upgrade Rails for you.

## Reporting a vulnerability

Please don't open a public issue, pull request or discussion for a
vulnerability.

Report it privately through GitHub instead:
[**Report a vulnerability**](https://github.com/seyhunak/twitter-bootstrap-rails/security/advisories/new)
(the repository's Security tab, then "Report a vulnerability").

Include the affected gem version, the Rails and Ruby versions, and steps or a
minimal app that reproduces it.

What to expect:

- An acknowledgement within 7 days.
- An assessment, and a fix plan if the report is accepted, within 30 days.
- If the report is accepted, a patch release, a GitHub security advisory, and
  credit to you unless you'd rather stay anonymous.
- If the report is declined, an explanation of why.

This is a volunteer-maintained project, so these are targets, not guarantees.
