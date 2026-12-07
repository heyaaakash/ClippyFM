#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${SDKROOT:-}" && -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk ]]; then
  export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
else
  export SDKROOT="${SDKROOT:-$(xcrun --show-sdk-path)}"
fi
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/private/tmp}/clippyfm-clang-cache"
fixture_dir="$PWD/.build/preview-fixture"
app="$fixture_dir/Preview Fixture.app"
mkdir -p "$app/Contents/MacOS" "$fixture_dir/data"
sips -z 64 64 screenshots/icon.png --out "$fixture_dir/data/fixture.png" >/dev/null
swiftc -swift-version 5 -parse-as-library -D CLIPPYFM_CLI -D CLIPPYFM_SCREENSHOTS -D CLIPPYFM_PREVIEW_TEST -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/*.swift Tests/PreviewFixture.swift -o "$app/Contents/MacOS/PreviewFixture"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>PreviewFixture</string>
<key>CFBundleIdentifier</key><string>local.clippy.preview-fixture</string>
<key>CFBundleName</key><string>Preview Fixture</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>LSEnvironment</key><dict><key>CLIPPYFM_PREVIEW_FIXTURES</key><string></string></dict>
</dict></plist>
PLIST
/usr/libexec/PlistBuddy -c "Set :LSEnvironment:CLIPPYFM_PREVIEW_FIXTURES $fixture_dir/data" "$app/Contents/Info.plist"
plutil -lint "$app/Contents/Info.plist"
printf 'Fixture: %s\n' "$app"
