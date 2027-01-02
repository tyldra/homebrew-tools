#!/usr/bin/env bash
# Checks what the formulas and casks download, reading them as text, without
# running their Ruby:
#   - each address is a release file of the tool's own repository,
#     https://github.com/tyldra/<name>/releases/download/v<version>/<file>,
#     and all of a file's addresses name one version
#   - the downloads have the SHA-256 values the file names, no more and no fewer
#   - GitHub's attestation says that repository's release workflow built each
#     one from that version's tag
# The tools' release workflows open the pull requests here and they merge by
# themselves, so this is what stands between a wrong or tampered file and
# everyone who runs brew upgrade.
#
# Usage: scripts/check-downloads.sh [file.rb...]   (default: every one)
# Needs curl, and gh signed in (GH_TOKEN in CI).
# scripts/check-downloads.test.sh proves that each check can fail.
set -euo pipefail

if [[ $# -eq 0 ]]
then
  cd "$(dirname "${BASH_SOURCE[0]}")/.."
  set -- Formula/*.rb Casks/*.rb
fi

work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT

pattern='^https://github\.com/tyldra/([a-z0-9-]+)/releases/download/(v[0-9.]+)/([A-Za-z0-9_.-]+)$'

sha256()
{
  if command -v sha256sum >/dev/null
  then
    sha256sum "$1"
  else
    shasum -a 256 "$1"
  fi | cut -d' ' -f1
}

# Prints why a file is refused. check returns after it, so that the next file
# is still checked.
refuse()
{
  echo "::error file=$1::$2"
}

# The caller tests its status, which turns errexit off in here: every command
# that can fail says what happens then.
check()
{
  local file="$1" name version urls sums url repository tag archive release="" got=""
  name="$(basename "${file}" .rb)"
  version="$(sed -nE 's/^ *version "([0-9.]+)"$/\1/p' "${file}")"
  urls="$(sed -nE 's/^ *url "([^"]+)".*/\1/p' "${file}" | sed "s/#{version}/${version}/g")"
  sums="$(sed -nE 's/^ *sha256 "([0-9a-f]{64})".*/\1/p' "${file}" | sort)"
  if [[ -z "${urls}" ]]
  then
    refuse "${file}" "names no download"
    return 1
  fi
  if [[ -n "${version}" ]]
  then
    release="v${version}"
  fi
  while IFS= read -r url
  do
    if [[ ! "${url}" =~ ${pattern} ]]
    then
      refuse "${file}" "${url} is not a tyldra release download"
      return 1
    fi
    repository="${BASH_REMATCH[1]}"
    tag="${BASH_REMATCH[2]}"
    archive="${BASH_REMATCH[3]}"
    if [[ "${repository}" != "${name}" ]]
    then
      refuse "${file}" "${url} downloads from tyldra/${repository}, not tyldra/${name}"
      return 1
    fi
    release="${release:-${tag}}"
    if [[ "${tag}" != "${release}" ]]
    then
      refuse "${file}" "${url} downloads from ${tag}, not ${release}"
      return 1
    fi
    if ! curl -fsSL --retry 3 -o "${work}/${archive}" "${url}"
    then
      refuse "${file}" "${url} did not download"
      return 1
    fi
    got+="$(sha256 "${work}/${archive}")"$'\n'
    if ! gh attestation verify "${work}/${archive}" --repo "tyldra/${name}" \
      --source-ref "refs/tags/${tag}" --signer-workflow "tyldra/${name}/.github/workflows/release.yml"
    then
      refuse "${file}" "${url} has no attestation from tyldra/${name}'s release workflow at ${tag}"
      return 1
    fi
  done <<<"${urls}"
  if [[ "$(printf '%s' "${got}" | sort)" != "${sums}" ]]
  then
    refuse "${file}" "the downloads do not have the SHA-256 values it names"
    return 1
  fi
  echo "${file}: every download matches its checksum and its attestation"
}

failed=0
for file in "$@"
do
  check "${file}" || failed=1
done
exit "${failed}"
