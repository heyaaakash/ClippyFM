#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
[[ $# == 0 ]] || { echo "Usage: $0" >&2; exit 1; }
./scripts/verify.sh
for target in arm64 x86_64; do CLIPPYFM_ARCH="$target" ./scripts/package.sh; done
stage="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-release.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
for target in arm64 x86_64; do cp "$packages_dir/ClippyFM-${version}-macos-${target}.dmg" "$stage/"; done
cp docs/RELEASE_NOTES.md "$stage/RELEASE_NOTES.md"
source_state=clean
[[ -z "$(git status --porcelain)" ]] || source_state=dirty
{
  printf 'version=%s\nbuild=%s\nsource_commit=%s\nsource_state=%s\n' "$version" "$build_number" "$(git rev-parse HEAD)" "$source_state"
  printf 'built_at_utc=%s\nhost_arch=%s\nmacos=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(uname -m)" "$(sw_vers -productVersion)"
  swift --version
  printf "sdk=%s\n" "${SDKROOT:-/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk (if available)}"
  echo 'Signing: ad-hoc, not notarized. Cross-compiled architecture has not been runtime verified.'
} > "$stage/BUILD_INFO.txt"
(cd "$stage" && shasum -a 256 ClippyFM-*.dmg RELEASE_NOTES.md BUILD_INFO.txt > SHA256SUMS.txt && shasum -a 256 -c SHA256SUMS.txt)
mkdir -p "$version_dir"
rm -rf "$release_dir"
mv "$stage" "$release_dir"
printf 'Prepared %s (%s source); no release created.\n' "$release_dir" "$source_state"
