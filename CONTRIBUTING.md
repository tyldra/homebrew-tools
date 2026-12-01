# Contributing

> Does this tap accept contributions, and how do its own changes land?

This repository is published for reading and use. It does not accept
issues, pull requests or feature requests. Report security problems
privately as described in [SECURITY.md](SECURITY.md).

## For maintainers

Each release of a tool opens a pull request here that writes its file and
merges it once CI passes: `Casks/chargectl.rb` from
[tyldra/chargectl](https://github.com/tyldra/chargectl), and
`Formula/keynook.rb` from [tyldra/keynook](https://github.com/tyldra/keynook).
To change one, edit the script that prints it in the tool's repository,
`scripts/cask.sh` or `scripts/formula.sh`; the next release brings the change
here. Never edit the URL or SHA-256 by hand.

Any tyldra tool, CLI or app, gets here the same way: a `homebrew` job in its
own release writes its formula or cask and opens the pull request through the
tyldra-release app. Copy the job from
[tyldra/keynook](https://github.com/tyldra/keynook)'s release (a formula) or
[tyldra/chargectl](https://github.com/tyldra/chargectl)'s (a cask), and give
the tool's repository the organization's `TAP_APP_CLIENT_ID` variable and
`TAP_APP_PRIVATE_KEY` secret. A tool with its own uninstall also gets `tests/<name>.sh`
here: the `install` job runs it after installing the formula, and it must
show that the uninstall leaves no Homebrew record, program, cached download
or, with nothing else from the tap installed, tap.

Check a change locally before opening its pull request:

```sh
brew tap tyldra/tools "$PWD"
brew style tyldra/tools
brew audit --strict --online --tap tyldra/tools
brew install --cask tyldra/tools/chargectl
brew install tyldra/tools/keynook
brew untap tyldra/tools
```

CI runs on Linux except for one leg of one job. `syntax` runs `brew
test-bot --only-tap-syntax` (style, readall and audit on every cask and
formula). `install` installs and tests each formula a pull request changes,
on macOS and on Linux; on Linux, test-bot skips a formula that requires macOS.
A pull request that changes no formula starts no Mac. `workflows` runs actionlint and zizmor when `.github` changes,
`changes` decides which of those two run, and `check` passes only when every
job passed or was rightly skipped. The `main` ruleset requires `check`.
When a `ci` run fails, `ci-retry` waits five minutes and re-runs its failed
jobs once, so a download that times out does not block a release. A second
failure stays red, and a run that a newer run of the same branch has replaced
is not re-run.

Every change lands by pull request, squash-merged with the pull request
title as the commit subject. Dependabot's weekly pull request for the
workflow actions' minor and patch updates is merged by
`dependabot-auto-merge`, which runs hourly, once `check` passes. A major
update doesn't merge by itself: the workflow opens a draft pull request on
`deps/major/…` from the same commit, for the changes it needs, and
Dependabot's own pull request closes when that one merges. Subjects use
`type(scope): summary`, such as `feat(chargectl): update to 0.2.0`: lowercase,
imperative, no trailing period, the scope being the cask's or formula's
name, left out for changes to the tap itself.
