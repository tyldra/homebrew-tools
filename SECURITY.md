# Security policy

> How do I report a security problem, and what can this tap reach?

## Report a problem privately

Use GitHub's private reporting:
<https://github.com/tyldra/homebrew-tools/security/advisories/new>.
If that page is unavailable, email yogeshprasad098@gmail.com instead. Do
not open a public issue. A problem in a tool itself belongs in that
tool's policy:
[chargectl's](https://github.com/tyldra/chargectl/security/policy),
[keynook's](https://github.com/tyldra/keynook/security/policy) or
[markyn's](https://github.com/tyldra/markyn/security/policy).

Only the latest `main` is supported. The project has one maintainer;
response time depends on their availability.

## What the tap can reach

A formula tells Homebrew what to download and where to put it. It
installs without administrator rights, inside Homebrew's own folders.

A cask installs an app into `/Applications`, and can reach further. Its
uninstall and zap steps remove what the app added elsewhere, and ask for
an administrator password (sudo) for system paths: chargectl's zap
removes its privileged helper, its launch daemon, its sudoers entry and
its folders under `/Library`. The casks also remove the quarantine flag
from the app they installed, because the releases are not notarized and
macOS would stop the first open. What a tool does once it runs, such as
installing a helper, its own README describes.

Each formula and cask names its release archives by URL and SHA-256.
Homebrew refuses a download whose checksum differs, so a changed archive
cannot install. The checksum comes from the release workflow of the
tool's own repository, which also attests the archive: `gh attestation
verify <archive> --repo tyldra/<tool>` shows where it was built. CI refuses a
formula or cask whose archives lack that attestation for their version's tag.

## Repository automation

The repository holds no secrets, and the CI jobs that check or install
anything have a read-only token. These can write, and none of them checks
out a pull request's code:

- `dependabot-auto-merge` merges and comments on Dependabot's pull requests.
- `ci-retry` re-runs a failed CI run's jobs.
- `spare-runners` cancels and restarts a maintainer's run that is waiting
  for a machine. CI's `waiting` job starts it.

Actions are pinned to full commit SHAs, and Dependabot proposes updates
weekly.

The repository's rules live in its GitHub settings. Only collaborators,
the release automation and Dependabot can open issues, pull requests or
comments; everyone else can read. Every change, an admin's included,
reaches `main` through a pull request that passes CI. Only the maintainers
in [`.github/MAINTAINERS`](.github/MAINTAINERS) change the workflows and
policies, apart from Dependabot's action updates. Nobody may force-push or
delete `main`. Secret scanning runs with push protection.
