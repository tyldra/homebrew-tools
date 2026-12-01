# Agent guidance

> How should an agent work in this repository?

## What this is

The Homebrew tap for tyldra's tools: `brew install
tyldra/tools/<name>`. It holds the `chargectl` cask, a menu bar app
for battery charge limits on Apple Silicon MacBooks, and the `keynook`
formula, a command-line API key manager backed by the system's secret store, for macOS and Linux. Their
sources live in `github.com/tyldra/chargectl` and `github.com/tyldra/keynook`. The tap accepts no outside issues or
pull requests; `CONTRIBUTING.md` says so and holds the maintainer workflow.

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

## Where things live

| Question | Owner |
| --- | --- |
| How do people install from the tap? | `README.md` |
| How does a change land? | `CONTRIBUTING.md` |
| How are security problems reported? | `SECURITY.md` |
| What does CI check? | `.github/workflows/ci.yml` |
| How do Dependabot's pull requests land? | `.github/workflows/dependabot-auto-merge.yml` merges minor and patch updates hourly once `check` passes, and opens a draft working pull request on `deps/major/…` for a major one |
| What happens when CI fails for an outside reason? | `.github/workflows/ci-retry.yml` re-runs the failed jobs once |
| What must pass before a pull request merges? | the `main` ruleset in GitHub settings: CI's `check` job |
| Which GitHub settings and rules apply? | GitHub, under Settings; the repository keeps no copy |

## Commits and writing

Subjects use `type(scope): summary` as `CONTRIBUTING.md` describes. No AI
attribution in commits, pull requests or issues: no `Co-authored-by` or
`Assisted-by` naming Claude, Cursor, Copilot or any model, and no
"Generated with" lines; strip any a tool adds. Commits, pushes of a work branch, and pull requests
merged through `check` need the user's request, in the conversation or in
standing instructions such as an automatic mode. Rewriting history, deleting
branches and changing GitHub settings need a request in the conversation. Documents are plain
and specific: sentence-case headings, no em dashes, no badges or emoji, no
claims beyond what was verified. Grade claims `verified`, `tested` or
`untested`.

## Skills

Before acting, load from the global `~/.agents/skills/`: `git` for any Git
command, `github` for pull requests, CI and releases, `code-review` to review
a change, `open-source-repo` for public-repository hygiene and CI workflows,
`engineering-judgment` for script or formula changes, `agents-md` for this
file, and `unslop` for anything people read.
