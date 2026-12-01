#!/usr/bin/env bash
# CI runs this after installing the keynook formula from this tap: keynook
# uninstall runs brew uninstall itself, and must leave no Homebrew record, no
# program, no cached download and, with nothing else from the tap installed,
# no tap. The runner is thrown away, so uninstall deleting its keys and
# settings is harmless; never run this on a computer of your own.
set -euo pipefail

fail() {
  echo "::error::tests/keynook.sh: $*"
  exit 1
}

prefix="$(brew --prefix)"
cache="$(brew --cache)"
keynook="${prefix}/bin/keynook"
"${keynook}" --version
"${keynook}" uninstall --yes

if brew list --formula keynook >/dev/null 2>&1; then
  fail "Homebrew still lists keynook"
fi
if [[ -e "${keynook}" ]]; then
  fail "${keynook} is still there"
fi
if compgen -G "${cache}/downloads/*keynook*" >/dev/null; then
  fail "Homebrew's cached download of keynook is still there"
fi
taps="$(brew tap)"
if grep -qx tyldra/tools <<<"${taps}"; then
  fail "the tyldra/tools tap is still added"
fi
echo "keynook uninstall removed the formula, the program, the cached download and the tap."
