# Agent guidance

> How should an agent work in this repository?

The user's instructions in the conversation override this file.

## What this is

The Homebrew tap for tyldra's tools: `brew install tyldra/tools/<name>`. Apps
are casks (`chargectl`, battery charge limits on Apple Silicon MacBooks) and
command-line tools are formulas (`keynook`, an API key manager). Each one's
source lives in `github.com/tyldra/<name>`. The tap accepts no outside issues or
pull requests; `CONTRIBUTING.md` says so and holds the maintainer workflow.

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
  `brew audit --strict --online` must pass. CI runs both on every cask and
  formula (`brew test-bot --only-tap-syntax`). Do not check a file with
  `brew style Casks/<name>.rb`: outside a tapped tap it applies rules taps
  do not use. Each is checked before release in its own repository:
  `./scripts/check.sh cask` in chargectl, `./scripts/check.sh formula` in
  keynook.

## Commands

| Purpose | Command |
| --- | --- |
| Use this checkout as the tap | `brew tap tyldra/tools "$PWD"` |
| Style | `brew style tyldra/tools` |
| Audit | `brew audit --strict --online --tap tyldra/tools` |
| Workflows | `actionlint` and `zizmor --offline --min-severity low .github/workflows` |
| Remove the tap afterwards | `brew untap tyldra/tools` |

CI's `syntax` job runs `brew test-bot --only-tap-syntax`, which covers
style, readall and audit. Never run `tests/<name>.sh` on your own computer:
it uninstalls the tool and deletes its data.

## Where things live

| Question | Owner |
| --- | --- |
| What is in the tap? | `README.md`, the catalog; install steps are in each tool's own README |
| How does a change land? | `CONTRIBUTING.md` |
| How are security problems reported? | `SECURITY.md` |
| What does CI check? | `.github/workflows/ci.yml` |
| How do Dependabot's pull requests land? | `.github/workflows/dependabot-auto-merge.yml` merges minor and patch updates hourly once `check` passes, only while the pull request is a single signed Dependabot commit; it comments on a major one and leaves it to a maintainer |
| What happens when CI fails for an outside reason? | `.github/workflows/ci-retry.yml` re-runs the failed jobs once, after five minutes |
| Who may change workflows, policy files and this file? | the maintainers in `.github/MAINTAINERS`; `protected-files` in `.github/workflows/pull-requests.yml` fails anyone else's pull request |
| What must pass before a pull request merges? | the `main` ruleset in GitHub settings: CI's `check` job |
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
  that times out does not block a release. A second failure stays red.

## Commits and writing

Subjects use `type(scope): summary` as `CONTRIBUTING.md` describes. No AI
attribution in commits, pull requests or issues: no `Co-authored-by` or
`Assisted-by` naming Claude, Cursor, Copilot or any model, and no
"Generated with" lines; strip any a tool adds. Commits, pushes of a work
branch and pull requests need the user's request, in the conversation or
in standing instructions such as an automatic mode. Tags, releases,
rewriting history, deleting branches and changing GitHub settings need a
request in the conversation. Documents are plain and specific:
sentence-case headings, no em dashes, no badges or emoji, no claims beyond
what was verified. Grade claims `verified`, `tested` or `untested`.

## Skills

Before changing a formula, a cask or a workflow, load `engineering-judgment`
if your setup has it; to review a change, `code-review`. Everyday
skills (Git, GitHub, CI, writing, this file) come from your own setup.
