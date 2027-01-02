#!/usr/bin/env bash
# Proves that scripts/check-downloads.sh accepts a correct formula and cask and
# refuses a wrong checksum, repository, tag or attestation. The files are made
# up, and stand-ins for curl and gh answer for them, so it needs no network.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
work="$(mktemp -d)"
trap 'rm -rf "${work}"' EXIT
mkdir "${work}/bin" "${work}/served" "${work}/attested"
export FIXTURES="${work}"

# curl ... -o <file> <url>: copies the served file of that name.
cat >"${work}/bin/curl" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
while [[ $# -gt 1 ]]
do
  if [[ "$1" == -o ]]
  then
    out="$2"
  fi
  shift
done
cp "${FIXTURES}/served/${1##*/}" "${out}"
STUB

# gh attestation verify <file> <options>: passes only with the options that
# were recorded for that file.
cat >"${work}/bin/gh" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
[[ "$1 $2" == "attestation verify" ]] || exit 2
file="$3"
shift 3
attested="$(cat "${FIXTURES}/attested/${file##*/}")"
[[ "$*" == "${attested}" ]] || exit 1
STUB
chmod +x "${work}/bin/curl" "${work}/bin/gh"

# digest <file>: puts the SHA-256 of a served file in sum.
digest()
{
  if command -v sha256sum >/dev/null
  then
    sum="$(sha256sum "${work}/served/$1")"
  else
    sum="$(shasum -a 256 "${work}/served/$1")"
  fi
  sum="${sum%% *}"
}

# publish <file> <repository> <tag>: serves a file with the attestation that
# the repository's release of that tag would have made.
publish()
{
  echo "$*" >"${work}/served/$1"
  printf '%s' "--repo tyldra/$2 --source-ref refs/tags/$3 --signer-workflow tyldra/$2/.github/workflows/release.yml" \
    >"${work}/attested/$1"
}

# formula <case> <macOS url> <its checksum> <Linux url> <its checksum>
formula()
{
  mkdir "${work}/$1"
  printf '%s\n' 'class Sample < Formula' "  url \"$2\"" "  sha256 \"$3\"" \
    '  livecheck do' '    url :stable' '  end' \
    '  on_linux do' "    url \"$4\"" "    sha256 \"$5\"" '  end' 'end' >"${work}/$1/sample.rb"
}

# cask <case> <url> <its checksum>, at version 1.0.0
cask()
{
  mkdir "${work}/$1"
  printf '%s\n' 'cask "sample" do' '  version "1.0.0"' "  sha256 \"$3\"" "  url \"$2\"" 'end' >"${work}/$1/sample.rb"
}

failures=0
# expect <case> <text the output must have> <exit status>
expect()
{
  local output status=0
  output="$(PATH="${work}/bin:${PATH}" "${here}/check-downloads.sh" "${work}/$1/sample.rb" 2>&1)" || status=$?
  if [[ "${status}" -eq "$3" && "${output}" == *"$2"* ]]
  then
    echo "ok: $1: $2"
  else
    echo "FAIL: $1: wanted exit $3 with \"$2\", got exit ${status}:"
    echo "${output}"
    failures=$((failures + 1))
  fi
}

releases=https://github.com/tyldra/sample/releases/download
mac="${releases}/v1.0.0/sample-1.0.0-macos.tar.gz"
linux="${releases}/v1.0.0/sample-1.0.0-linux.tar.gz"
publish sample-1.0.0-macos.tar.gz sample v1.0.0
publish sample-1.0.0-linux.tar.gz sample v1.0.0
digest sample-1.0.0-macos.tar.gz
mac_sum="${sum}"
digest sample-1.0.0-linux.tar.gz
linux_sum="${sum}"
matches="every download matches its checksum and its attestation"

formula good-formula "${mac}" "${mac_sum}" "${linux}" "${linux_sum}"
expect good-formula "${matches}" 0

cask good-cask "${releases}/v#{version}/sample-#{version}-macos.tar.gz" "${mac_sum}"
expect good-cask "${matches}" 0

formula wrong-checksum "${mac}" "${mac_sum}" "${linux}" "${mac_sum}"
expect wrong-checksum "do not have the SHA-256 values" 1

# Both checksums are right, but each is the other download's.
formula swapped-checksums "${mac}" "${linux_sum}" "${linux}" "${mac_sum}"
expect swapped-checksums "do not have the SHA-256 values" 1

formula missing-checksum "${mac}" "${mac_sum}" "${linux}" ""
expect missing-checksum "do not have the SHA-256 values" 1

formula not-a-release https://example.com/sample-1.0.0-macos.tar.gz "${mac_sum}" "${linux}" "${linux_sum}"
expect not-a-release "is not a tyldra release download" 1

publish other-1.0.0.tar.gz other v1.0.0
digest other-1.0.0.tar.gz
cask wrong-repository https://github.com/tyldra/other/releases/download/v1.0.0/other-1.0.0.tar.gz "${sum}"
expect wrong-repository "downloads from tyldra/other, not tyldra/sample" 1

publish sample-0.9.0.tar.gz sample v0.9.0
digest sample-0.9.0.tar.gz
old_sum="${sum}"
cask cask-at-another-tag "${releases}/v0.9.0/sample-0.9.0.tar.gz" "${old_sum}"
expect cask-at-another-tag "downloads from v0.9.0, not v1.0.0" 1

formula formula-with-two-tags "${mac}" "${mac_sum}" "${releases}/v0.9.0/sample-0.9.0.tar.gz" "${old_sum}"
expect formula-with-two-tags "downloads from v0.9.0, not v1.0.0" 1

formula not-there "${releases}/v1.0.0/gone.tar.gz" "${mac_sum}" "${linux}" "${linux_sum}"
expect not-there "did not download" 1

mkdir "${work}/no-download"
echo 'class Sample < Formula' >"${work}/no-download/sample.rb"
expect no-download "names no download" 1

# Without arguments it checks the whole tap, subfolders included.
mkdir -p "${work}/tap/scripts" "${work}/tap/Formula" "${work}/tap/Casks/s"
cp "${here}/check-downloads.sh" "${work}/tap/scripts/"
cp "${work}/good-formula/sample.rb" "${work}/tap/Formula/"
cp "${work}/no-download/sample.rb" "${work}/tap/Casks/s/"
status=0
output="$(PATH="${work}/bin:${PATH}" "${work}/tap/scripts/check-downloads.sh" 2>&1)" || status=$?
if [[ "${status}" -eq 1 && "${output}" == *"Formula/sample.rb: ${matches}"* && "${output}" == *"Casks/s/sample.rb::names no download"* ]]
then
  echo "ok: whole tap: a cask in a subfolder is checked"
else
  echo "FAIL: whole tap: the cask in a subfolder was not refused, got exit ${status}:"
  echo "${output}"
  failures=$((failures + 1))
fi

# The right address and checksum, but another repository's or tag's build.
publish sample-1.0.0-macos.tar.gz other v1.0.0
digest sample-1.0.0-macos.tar.gz
cask built-elsewhere "${mac}" "${sum}"
expect built-elsewhere "has no attestation from tyldra/sample's release workflow at v1.0.0" 1

publish sample-1.0.0-macos.tar.gz sample v0.9.0
digest sample-1.0.0-macos.tar.gz
cask built-from-another-tag "${mac}" "${sum}"
expect built-from-another-tag "has no attestation from tyldra/sample's release workflow at v1.0.0" 1

if [[ "${failures}" -ne 0 ]]
then
  echo "${failures} case(s) failed."
  exit 1
fi
echo "check-downloads.sh: every case passed."
