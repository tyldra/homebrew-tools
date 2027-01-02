#!/usr/bin/env bash
# Decides which of CI's jobs a change needs, from the files it touches. The
# "changes" job in .github/workflows/ci.yml runs it; run it yourself to see
# what CI will check.
#
#   scripts/ci-scope.sh areas <base>         the areas changed since <base>, a
#                                            commit; an empty or unknown one
#                                            means everything
#   scripts/ci-scope.sh classify <path>...   the areas of the named files
#
# It prints one line per area, for GITHUB_OUTPUT:
#   syntax     brew style, readall and audit
#   downloads  checksums and attestations, and the scripts' own tests
#   install    installs formulas on macOS and Linux; the only area with a Mac
#   workflows  actionlint and zizmor
#
# A file no list names needs everything, so that a new kind of file, such as
# tap_migrations.json, is never merged unchecked. scripts/ci-scope.test.sh
# holds the cases.
set -euo pipefail

usage()
{
  echo "Usage: scripts/ci-scope.sh areas <base> | classify <path>..." >&2
  exit 2
}

classify()
{
  local syntax=false downloads=false install=false workflows=false file
  for file in "$@"
  do
    case "${file}" in
      Formula/*.rb)
        syntax=true
        downloads=true
        install=true
        ;;
      Casks/*.rb)
        syntax=true
        downloads=true
        ;;
      tests/*.sh)
        syntax=true
        install=true
        ;;
      scripts/ci-scope.sh | .github/workflows/ci.yml)
        syntax=true
        downloads=true
        install=true
        workflows=true
        ;;
      scripts/check.sh)
        syntax=true
        downloads=true
        workflows=true
        ;;
      scripts/*.sh)
        syntax=true
        downloads=true
        ;;
      .github/*)
        workflows=true
        ;;
      # No check reads these.
      *.md | LICENSE | .editorconfig | .gitignore) ;;
      *)
        echo "ci-scope: no list names ${file}, so everything is checked" >&2
        syntax=true
        downloads=true
        install=true
        workflows=true
        ;;
    esac
  done
  printf '%s\n' "syntax=${syntax}" "downloads=${downloads}" "install=${install}" "workflows=${workflows}"
}

[[ $# -gt 0 ]] || usage
mode="$1"
shift
case "${mode}" in
  areas)
    [[ $# -eq 1 ]] || usage
    files=()
    if [[ "$1" =~ ^[0-9a-f]{40}$ ]] && list="$(git -c core.quotePath=false diff --name-only --no-renames "$1" HEAD)"
    then
      while IFS= read -r file
      do
        if [[ -n "${file}" ]]
        then
          files+=("${file}")
        fi
      done <<<"${list}"
    else
      echo "ci-scope: the change is unknown, so everything is checked" >&2
      files=(.github/workflows/ci.yml)
    fi
    classify ${files[@]+"${files[@]}"}
    ;;
  classify)
    classify "$@"
    ;;
  *)
    usage
    ;;
esac
