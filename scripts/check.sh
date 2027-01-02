#!/usr/bin/env bash
# Runs the checks that need no Homebrew; CI runs the same ones with --all.
# brew style, readall, audit and the install tests are CI's: they need this tap
# in Homebrew (CONTRIBUTING.md, Checking a change).
#
# Usage: scripts/check.sh [--all] [stage...]
#
#   downloads  every download's address, checksum and attestation
#              (scripts/check-downloads.sh; needs the network and gh signed in)
#   test       the tests of the scripts here
#   shell      shellcheck on every shell script, with brew style's options
#   workflows  actionlint, and zizmor on .github
#
# Without a stage it runs them all. A missing tool skips its stage and says
# so; with --all it fails.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

usage()
{
  sed -n '2,/^set -euo/p' scripts/check.sh | sed -e '$d' -e 's/^# \{0,1\}//'
}

strict=false
stages=()
for argument in "$@"
do
  case "${argument}" in
    --all)
      strict=true
      ;;
    downloads | test | shell | workflows)
      stages+=("${argument}")
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      usage >&2
      exit 2
      ;;
  esac
done
if [[ "${#stages[@]}" -eq 0 ]]
then
  stages=(downloads test shell workflows)
fi

failed=()

# run <stage> <command>...: the command's first word must be there.
run()
{
  local stage="$1"
  shift
  echo "==> ${stage}: $*"
  if ! command -v "$1" >/dev/null
  then
    echo "skipped: $1 is not installed"
    if [[ "${strict}" == true ]]
    then
      failed+=("${stage}")
    fi
  elif ! "$@"
  then
    failed+=("${stage}")
  fi
}

for stage in "${stages[@]}"
do
  case "${stage}" in
    downloads)
      run downloads scripts/check-downloads.sh
      ;;
    test)
      run test scripts/ci-scope.test.sh
      run test scripts/check-downloads.test.sh
      ;;
    shell)
      run shell shellcheck --shell=bash --enable=all --external-sources scripts/*.sh tests/*.sh
      ;;
    *)
      run workflows actionlint
      run workflows zizmor --offline --min-severity low .github
      ;;
  esac
done

if [[ "${#failed[@]}" -gt 0 ]]
then
  echo "Failed: ${failed[*]}" >&2
  exit 1
fi
echo "Every check that ran passed."
