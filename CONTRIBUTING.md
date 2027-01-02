# This tap takes no outside changes

It is published to read, use and fork. Only its maintainers can open issues and
pull requests here, so please don't prepare a change for it. A problem with a
tool, or with installing it, goes to that tool's own repository, linked in the
[README](README.md).

Found a security problem? Report it privately, as [SECURITY.md](SECURITY.md)
says. Your fork is yours under [Apache-2.0](LICENSE).

## For maintainers

Each release of a tool that ships here opens a pull request that writes its
file and merges it once CI passes: a cask for an app, such as
`Casks/chargectl.rb` from [tyldra/chargectl](https://github.com/tyldra/chargectl),
or a formula for a command-line tool, such as `Formula/keynook.rb` from
[tyldra/keynook](https://github.com/tyldra/keynook). To change one, edit the
script that prints it in the tool's repository, `scripts/cask.sh` or
`scripts/formula.sh`; the next release brings the change here. Never edit the
URL or SHA-256 by hand.

### Adding a tool

Any tyldra tool, command line or app, gets here the same way:

1. Its release attaches its archives (a macOS app's `.zip` or `.dmg`; a
   command-line tool's for macOS, and for Linux when it runs there) with a
   build provenance attestation.
2. A script in its repository prints the formula or cask, and a `homebrew` job
   in its release opens the pull request through the tyldra-release app. The
   app's `TAP_APP_PRIVATE_KEY` secret and `TAP_APP_CLIENT_ID` variable sit in
   the tool's `release` environment, which only `v*` tags can use; never in an
   organization or repository secret, which every branch's jobs can read. Copy
   the job from keynook (a formula) or chargectl (a cask). The tap itself holds
   no secrets.
3. A formula whose tool has its own uninstall also gets `tests/<name>.sh`
   here, which CI runs after installing it: it must remove the program,
   Homebrew's record, the cached download and this tap. A cask is installed
   and uninstalled by its own release's tests, so a cask update starts no Mac
   here.
4. A row in `README.md`, under Catalog, and its policy in `SECURITY.md`, once
   its first release is here.
5. An `area: <name>` label, which a maintainer creates on GitHub.

### Files only maintainers change

Only the maintainers in [`.github/MAINTAINERS`](.github/MAINTAINERS)
change these. A pull request from anyone else that touches one fails the
`protected-files` check in `.github/workflows/pull-requests.yml`:

- `.github/`: workflows, Dependabot and MAINTAINERS (Dependabot may update
  action pins in workflow files while every commit is its own signed one)
- `LICENSE`, `SECURITY.md`, `CONTRIBUTING.md` and other policy files
- `AGENTS.md` and other agent instruction or settings files
- `scripts/`, which decides what CI checks and which downloads it accepts

Formulas, casks and `tests/` stay open: the tools' release pull requests
change them.

### Checking a change

```sh
./scripts/check.sh
```

It checks every download's address, checksum and attestation, tests the
scripts, and runs shellcheck, actionlint and zizmor; `--help` lists the
stages. It installs nothing. The download check needs `gh` signed in.

Homebrew's own checks need this checkout as the tap. CI runs them, so do it
by hand only when you have to, and only on a computer without `tyldra/tools`:
the last command removes that tap. Homebrew clones the checkout, so commit
first.

```sh
brew tap tyldra/tools "$PWD"
brew style tyldra/tools
brew audit --strict --online --tap tyldra/tools
brew untap tyldra/tools
```

CI runs on Linux except for one leg of one job. `changes` picks the jobs a
change needs with `scripts/ci-scope.sh`; a file the script does not know needs
all of them. `syntax` runs `brew test-bot --only-tap-syntax` (style, readall
and audit on every cask and formula, and shellcheck and shfmt on the shell
scripts). `provenance` runs `./scripts/check.sh` for the downloads and the
scripts' tests. `install` installs and tests each formula a pull request
changes, on macOS and on Linux, and runs its `tests/<name>.sh`; on Linux, a
formula that requires macOS is skipped. A cask update starts no Mac.
`workflows` runs actionlint and zizmor when `.github` changes, and `check`
passes only when every job passed or was rightly skipped. The `main` ruleset
requires `check` and `protected-files`.
When a `ci` run fails, `ci-retry` waits five minutes and re-runs its failed
jobs once, so a download that times out does not block a release. A second
failure stays red. Jobs that GitHub had no machine for start again for two
hours, and a run that a newer run of the same branch has replaced
is not re-run.

Every change lands by pull request, squash-merged with the pull request
title as the commit subject. Dependabot's weekly pull request for the
workflow actions' minor and patch updates is merged by
`dependabot-auto-merge`, which runs hourly, once `check` passes and only
while the pull request is a single signed Dependabot commit. A major update
doesn't merge by itself: the workflow comments on it once and leaves it to a
maintainer, who merges it, or opens their own pull request from its commit
when the update needs other changes. Subjects use
`type(scope): summary`, such as `feat(chargectl): update to 0.2.0`: lowercase,
imperative, no trailing period, the scope being the cask's or formula's
name, left out for changes to the tap itself.
