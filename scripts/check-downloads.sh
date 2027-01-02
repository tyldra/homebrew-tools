#!/usr/bin/env bash
# Checks what the formulas and casks download, reading them as text, without
# running their Ruby:
#   - each address is a release file of the tool's own repository,
#     https://github.com/tyldra/<name>/releases/download/v<version>/<file>,
#     and all of a file's addresses name one version
#   - each download has the SHA-256 the file names for it: the first checksum in
#     the file belongs to its first address, and so on, with none left over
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
  # Homebrew reads the subfolders of these two as well.
  files="$(find Formula Casks -name '*.rb' | sort)"
  while IFS= read -r file
  do
    set -- "$@" "${file}"
  done <<<"${files}"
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

# Says why a file is refused and makes the script fail at its end. check
# returns after it, so that the next file is still checked.
failed=0
refuse()
{
  echo "::error file=$1::$2"
  failed=1
}

check()
{
  local file="$1" name version urls sums url repository tag archive release="" got
  : >"${work}/sums"
  name="$(basename "${file}" .rb)"
  version="$(sed -nE 's/^ *version "([0-9.]+)"$/\1/p' "${file}")"
  urls="$(sed -nE 's/^ *url "([^"]+)".*/\1/p' "${file}" | sed "s/#{version}/${version}/g")"
  sums="$(sed -nE 's/^ *sha256 "([0-9a-f]{64})".*/\1/p' "${file}")"
  if [[ -z "${urls}" ]]
  then
    refuse "${file}" "names no download"
    return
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
      return
    fi
    repository="${BASH_REMATCH[1]}"
    tag="${BASH_REMATCH[2]}"
    archive="${BASH_REMATCH[3]}"
    if [[ "${repository}" != "${name}" ]]
    then
      refuse "${file}" "${url} downloads from tyldra/${repository}, not tyldra/${name}"
      return
    fi
    release="${release:-${tag}}"
    if [[ "${tag}" != "${release}" ]]
    then
      refuse "${file}" "${url} downloads from ${tag}, not ${release}"
      return
    fi
    if ! curl -fsSL --retry 3 -o "${work}/${archive}" "${url}"
    then
      refuse "${file}" "${url} did not download"
      return
    fi
    sha256 "${work}/${archive}" >>"${work}/sums"
    if ! gh attestation verify "${work}/${archive}" --repo "tyldra/${name}" \
      --source-ref "refs/tags/${tag}" --signer-workflow "tyldra/${name}/.github/workflows/release.yml"
    then
      refuse "${file}" "${url} has no attestation from tyldra/${name}'s release workflow at ${tag}"
      return
    fi
  done <<<"${urls}"
  got="$(cat "${work}/sums")"
  if [[ "${got}" != "${sums}" ]]
  then
    refuse "${file}" "the downloads do not have the SHA-256 values it names"
    return
  fi
  echo "${file}: every download matches its checksum and its attestation"
}

for file in "$@"
do
  check "${file}"
done
exit "${failed}"
