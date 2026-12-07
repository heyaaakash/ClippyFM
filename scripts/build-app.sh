#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
if [[ -z "${SDKROOT:-}" && -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk ]]; then
  export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
else
  export SDKROOT="${SDKROOT:-$(xcrun --show-sdk-path)}"
fi
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/private/tmp}/clippyfm-clang-cache"
export SWIFTPM_MODULECACHE_OVERRIDE="${TMPDIR:-/private/tmp}/clippyfm-swiftpm-cache"
build_args=(--disable-sandbox --scratch-path ".build/release-${architecture}" -c release --triple "${architecture}-apple-macosx15.0")
swift build "${build_args[@]}" -debug-info-format none
binary_dir="$(swift build "${build_args[@]}" --show-bin-path)"
[[ "$(lipo -archs "$binary_dir/ClippyFM")" == "$architecture" ]] || { echo "Unexpected executable architecture" >&2; exit 1; }
stage="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-build.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
bundle="$stage/ClippyFM.app"
mkdir -p "$bundle/Contents/MacOS" "$bundle/Contents/Resources/AssetsSrc"
cp "$binary_dir/ClippyFM" "$bundle/Contents/MacOS/ClippyFM"
iconutil -c icns ClippyFM/BuildIcons/MyIcon.iconset -o "$bundle/Contents/Resources/ClippyFM.icns"
cp ClippyFM/AssetsSrc/status_icon*.png "$bundle/Contents/Resources/AssetsSrc/"
cp ClippyFM/Localizable.strings "$bundle/Contents/Resources/"
cp LICENSE "$bundle/Contents/Resources/LICENSE.txt"
cat > "$bundle/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>ClippyFM</string>
  <key>CFBundleDisplayName</key><string>ClippyFM</string>
  <key>CFBundleIdentifier</key><string>aakash.ClippyFM</string>
  <key>CFBundleExecutable</key><string>ClippyFM</string>
  <key>CFBundleIconFile</key><string>ClippyFM.icns</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${version}</string>
  <key>CFBundleVersion</key><string>${build_number}</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>LSApplicationCategoryType</key><string>public.utilities</string>
  <key>LSUIElement</key><true/>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
plutil -lint "$bundle/Contents/Info.plist"
codesign --force --sign - --entitlements scripts/distribution.entitlements "$bundle"
codesign --verify --deep --strict --verbose=2 "$bundle"
mkdir -p "$app_dir"
rm -rf "$app"
ditto "$bundle" "$app"
printf 'Built %s (ad-hoc signed; not notarized)\n' "$app"
