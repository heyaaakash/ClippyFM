#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
./scripts/build-app.sh
stage="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-test-app.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
test_app="$stage/ClippyFM Test.app"
ditto "$app" "$test_app"
plist="$test_app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleIdentifier aakash.ClippyFM.Test' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleName ClippyFM Test' "$plist"
/usr/libexec/PlistBuddy -c 'Set :CFBundleDisplayName ClippyFM Test' "$plist"
plutil -lint "$plist"
codesign --force --sign - --entitlements scripts/distribution.entitlements "$test_app"
codesign --verify --deep --strict --verbose=2 "$test_app"
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$plist")" == aakash.ClippyFM.Test ]]
[[ "$(lipo -archs "$test_app/Contents/MacOS/ClippyFM")" == "$architecture" ]]
mkdir -p "$version_dir/test/$architecture"
output="$version_dir/test/$architecture/ClippyFM Test.app"
rm -rf "$output"
ditto "$test_app" "$output"
printf 'Test app: %s\n' "$output"
