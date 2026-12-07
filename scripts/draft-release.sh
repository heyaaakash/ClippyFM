#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
[[ $# == 0 ]] || { echo "Usage: $0" >&2; exit 1; }
command -v gh >/dev/null || { echo "Install and authenticate GitHub CLI." >&2; exit 1; }
[[ -z "$(git status --porcelain)" ]] || { echo "Commit changes and prepare a clean release first." >&2; exit 1; }
tag="v$version"
commit="$(git rev-parse HEAD)"
repo=heyaaakash/ClippyFM
[[ "$(git rev-parse "refs/tags/$tag^{commit}")" == "$commit" ]] || { echo "Tag $tag must point to HEAD." >&2; exit 1; }
[[ "$(gh api "repos/$repo/commits/$tag" --jq .sha)" == "$commit" ]] || { echo "Push the tag first." >&2; exit 1; }
for line in "version=$version" "build=$build_number" "source_commit=$commit" "source_state=clean"; do
  grep -Fqx -- "$line" "$release_dir/BUILD_INFO.txt" || { echo "Release provenance mismatch; prepare it again." >&2; exit 1; }
done
cmp docs/RELEASE_NOTES.md "$release_dir/RELEASE_NOTES.md"
if grep -Fq "Release notes and compatibility claims need review" "$release_dir/RELEASE_NOTES.md"; then
  echo "Replace the placeholder release notes before creating a draft." >&2
  exit 1
fi
(cd "$release_dir" && shasum -a 256 -c SHA256SUMS.txt)
for target in arm64 x86_64; do [[ -f "$release_dir/ClippyFM-${version}-macos-${target}.dmg" ]]; done
gh release create "$tag" "$release_dir/ClippyFM-${version}-macos-arm64.dmg" \
  "$release_dir/ClippyFM-${version}-macos-x86_64.dmg" "$release_dir/SHA256SUMS.txt" \
  "$release_dir/BUILD_INFO.txt" "$release_dir/RELEASE_NOTES.md" --repo "$repo" --draft --verify-tag \
  --title "ClippyFM $tag" --notes-file "$release_dir/RELEASE_NOTES.md"
