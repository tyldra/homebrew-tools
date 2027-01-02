#!/usr/bin/env bash
# Checks which areas scripts/ci-scope.sh picks for a change. Add a case with
# every entry in its lists.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
failures=0

# expect <areas, or none> <ci-scope.sh argument>...
expect()
{
  local want="$1" got
  shift
  got="$("${here}/ci-scope.sh" "$@" 2>/dev/null | sed -n 's/=true$//p' | paste -sd ' ' -)" || got="an error"
  if [[ "${got:-none}" == "${want}" ]]
  then
    echo "ok: $*: ${want}"
  else
    echo "FAIL: $*: wanted ${want}, got ${got:-none}"
    failures=$((failures + 1))
  fi
}

everything="syntax downloads install workflows"

expect "syntax downloads install" classify Formula/keynook.rb
# A cask update starts no Mac.
expect "syntax downloads" classify Casks/chargectl.rb
expect "syntax install" classify tests/keynook.sh
expect "syntax downloads" classify scripts/check-downloads.sh
expect "syntax downloads workflows" classify scripts/check.sh
expect "workflows" classify .github/workflows/ci-retry.yml
expect "workflows" classify .github/dependabot.yml
expect "${everything}" classify .github/workflows/ci.yml
expect "${everything}" classify scripts/ci-scope.sh
expect "none" classify README.md AGENTS.md LICENSE .editorconfig .gitignore
expect "syntax downloads workflows" classify README.md Casks/markyn.rb .github/dependabot.yml

# Homebrew reads these from a tap, and no list names them.
expect "${everything}" classify tap_migrations.json
expect "${everything}" classify README.md Aliases/kn
expect "${everything}" classify cmd/brew-hello.rb

# An unknown base is not an unchanged one.
expect "${everything}" areas ""
expect "${everything}" areas 0000000000000000000000000000000000000000
head="$(git -C "${here}" rev-parse HEAD)"
expect "none" areas "${head}"

if [[ "${failures}" -ne 0 ]]
then
  echo "${failures} case(s) failed."
  exit 1
fi
echo "ci-scope.sh: every case passed."
