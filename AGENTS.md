# AGENTS.md

The user's instructions in the conversation override this file.

## What this is

The Homebrew tap for tyldra's tools: `brew install tyldra/tools/<name>`. Apps
are casks and command-line tools are formulas; `README.md` lists them. Each
one's source lives in `github.com/tyldra/<name>`. The tap accepts no outside
issues or pull requests; `CONTRIBUTING.md` says so and holds the maintainer workflow.

## Profile

Visibility public, collaboration off, kind other (a Homebrew tap).
Platforms: formulas for macOS and Linux, casks for macOS. Release channel:
this tap is the Homebrew channel of each tool listed in `README.md`.

## Rules

- A cask's or formula's URL, version and SHA-256 come from the tool's
  release workflow, which opens the pull request that updates it and
  attaches the same file to the release. Never type or guess a checksum.
- Casks and formulas install prebuilt release archives and build no bottles.
- Keep each one to what Homebrew's audit accepts: `brew style` and
  `brew audit --strict --online` must pass. CI checks every cask and formula
  with `brew test-bot --only-tap-syntax`, which runs the audit without
  `--strict` and `--online`. Do not check a file with
  `brew style Casks/<name>.rb`: outside a tapped tap it applies rules taps
  do not use. Each is checked before release in its own repository, by
  `scripts/check-cask.sh` or `scripts/check-formula.sh`.

## Commands

| Purpose | Command |
| --- | --- |
| Everything but Homebrew's checks; run it before reporting done | `./scripts/check.sh` |
| One stage (`downloads`, `test`, `shell` or `workflows`) | `./scripts/check.sh test` |
| What CI will run for some files | `./scripts/ci-scope.sh classify <path>...` |

CI runs Homebrew's checks (`brew test-bot --only-tap-syntax`: style, readall
and audit). Run these locally only when the user asks: tapping and untapping
change this Mac's Homebrew, and `brew untap tyldra/tools` would remove the
user's own installed tap.

| Purpose | Command |
| --- | --- |
| Use this checkout as the tap | `brew tap tyldra/tools "$PWD"` |
| Style | `brew style tyldra/tools` |
| Audit | `brew audit --strict --online --tap tyldra/tools` |
| Remove the tap afterwards | `brew untap tyldra/tools` |

Shell scripts follow Homebrew's style, which CI enforces with shfmt: a
function's `{`, `then` and `do` go on their own line. Never run
`tests/<name>.sh` on your own computer: it uninstalls the tool and deletes its
data.

## Where things live

| Question | Owner |
| --- | --- |
| What is in the tap? | `README.md`, the catalog; install steps are in each tool's own README |
| How does a change land? | `CONTRIBUTING.md` |
| How are security problems reported? | `SECURITY.md` |
| What does CI check? | `.github/workflows/ci.yml`; `scripts/ci-scope.sh` picks the jobs, `scripts/check-downloads.sh` checks the downloads |
| How do Dependabot's pull requests land? | `.github/workflows/dependabot-auto-merge.yml` merges minor and patch updates hourly once `check` passes, only while the pull request is a single signed Dependabot commit; it comments on a major one and leaves it to a maintainer |
| What happens when CI fails for an outside reason? | `.github/workflows/ci-retry.yml` re-runs the failed jobs once, after five minutes, and for two hours those that got no machine |
| What happens when GitHub has no machine for the maintainer's own run? | `.github/workflows/spare-runners.yml` moves its waiting jobs to Blacksmith; the other tyldra repositories have this workflow too, so change it in all of them together |
| Who may change workflows, policy files and this file? | the maintainers in `.github/MAINTAINERS`; `protected-files` in `.github/workflows/pull-requests.yml` fails anyone else's pull request |
| What must pass before a pull request merges? | the `main` ruleset in GitHub settings: CI's `check` job and `protected-files` |
| Which GitHub settings and rules apply? | GitHub, under Settings; the repository keeps no copy |

## Owner decisions

- GitHub's auto-merge setting is on. The tools' release workflows open
  their tap pull requests through the tyldra-release app and arm
  auto-merge, so those merge by themselves once `check` passes.
- Any other merge into this tap is publishing: every merge to `main`
  reaches everyone who runs `brew upgrade`. A hand merge needs an explicit
  request in the conversation, whatever the automatic mode says. Never arm
  auto-merge on a pull request without that request.
- `ci-retry` stays: it re-runs a failed CI run's jobs once, so a download
  that times out does not block a release. A second failure stays red. Jobs
  that got no machine start again for two hours.

## Writing

Documents are plain and specific: sentence-case headings, no em dashes, no
badges or emoji, no claims beyond what was verified. Grade claims `verified`,
`tested` or `untested`.

## Skills

The global skill router applies. Also here:
- A cask or formula version, URL or hash change is a release: load `release`.

Git, GitHub, releases and attribution: the user's global policy.
