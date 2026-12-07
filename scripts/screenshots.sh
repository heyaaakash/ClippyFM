#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${SDKROOT:-}" && -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk ]]; then
  export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
else
  export SDKROOT="${SDKROOT:-$(xcrun --show-sdk-path)}"
fi
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/private/tmp}/clippyfm-clang-cache"
mkdir -p .build/checks screenshots
swiftc -swift-version 5 -parse-as-library -D CLIPPYFM_CLI -D CLIPPYFM_SCREENSHOTS -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/*.swift Tests/ScreenshotRenderer.swift -o .build/checks/ClippyFMScreenshots
stage="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-screenshots.XXXXXX")"
trap 'rm -rf "$stage"' EXIT
.build/checks/ClippyFMScreenshots "$stage"
for image in grid-light grid-dark list-light list-dark settings-light settings-dark; do
  cp "$stage/$image.png" "screenshots/$image.png"
done
