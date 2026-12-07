#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
./scripts/build-app.sh
mkdir -p "$packages_dir"
name="ClippyFM-${version}-macos-${architecture}.dmg"
archive="$packages_dir/$name"
work_dir="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-package.XXXXXX")"
mount_dir="$work_dir/mounted"
mounted=0
cleanup() {
  if [[ "$mounted" == 1 ]]; then hdiutil detach "$mount_dir" -quiet || return 1; fi
  rm -rf "$work_dir"
}
trap cleanup EXIT
mkdir -p "$work_dir/staging" "$mount_dir"
ditto "$app" "$work_dir/staging/ClippyFM.app"
ln -s /Applications "$work_dir/staging/Applications"
hdiutil create -quiet -volname "ClippyFM $version" -srcfolder "$work_dir/staging" -format UDZO -ov "$work_dir/$name"
hdiutil verify -quiet "$work_dir/$name"
hdiutil attach -readonly -nobrowse -mountpoint "$mount_dir" -quiet "$work_dir/$name"
mounted=1
extracted="$mount_dir/ClippyFM.app"
[[ -L "$mount_dir/Applications" && "$(readlink "$mount_dir/Applications")" == /Applications ]]
codesign --verify --deep --strict --verbose=2 "$extracted"
plutil -lint "$extracted/Contents/Info.plist"
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$extracted/Contents/Info.plist")" == "$version" ]]
[[ "$(/usr/libexec/PlistBuddy -c 'Print CFBundleVersion' "$extracted/Contents/Info.plist")" == "$build_number" ]]
[[ "$(lipo -archs "$extracted/Contents/MacOS/ClippyFM")" == "$architecture" ]]
cmp "$app/Contents/MacOS/ClippyFM" "$extracted/Contents/MacOS/ClippyFM"
cmp LICENSE "$extracted/Contents/Resources/LICENSE.txt"
hdiutil detach "$mount_dir" -quiet
mounted=0
mv "$work_dir/$name" "$archive"
(cd "$packages_dir" && shasum -a 256 "$name" > "$name.sha256" && shasum -a 256 -c "$name.sha256")
printf 'Packaged %s (ad-hoc signed; not notarized)\n' "$archive"
