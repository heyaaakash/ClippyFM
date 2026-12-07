#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z "${SDKROOT:-}" && -d /Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk ]]; then
  export SDKROOT=/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk
else
  export SDKROOT="${SDKROOT:-$(xcrun --show-sdk-path)}"
fi
export CLANG_MODULE_CACHE_PATH="${TMPDIR:-/private/tmp}/clippyfm-clang-cache"
mkdir -p .build/checks
swiftc -swift-version 5 -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/ClipboardItem.swift Tests/ClipboardItemChecks.swift -o .build/checks/ClipboardItemChecks
.build/checks/ClipboardItemChecks

test_dir="$(mktemp -d "${TMPDIR:-/private/tmp}/clippyfm-storage-check.XXXXXX")"
trap 'rm -rf "$test_dir"' EXIT
swiftc -swift-version 5 -D CLIPPYFM_TESTS -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/ClipboardItem.swift ClippyFM/Preferences.swift ClippyFM/ClipboardStorage.swift Tests/ClipboardStorageChecks.swift -o .build/checks/ClipboardStorageChecks
CLIPPYFM_TEST_DIRECTORY="$test_dir" .build/checks/ClipboardStorageChecks
swiftc -swift-version 5 -D CLIPPYFM_TESTS -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/Preferences.swift ClippyFM/GlobalHotKey.swift Tests/HotkeyChecks.swift -o .build/checks/HotkeyChecks
.build/checks/HotkeyChecks
swiftc -swift-version 5 -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/QuickCopy.swift Tests/QuickCopyChecks.swift -o .build/checks/QuickCopyChecks
.build/checks/QuickCopyChecks
swiftc -swift-version 5 -sdk "$SDKROOT" -module-cache-path "$CLANG_MODULE_CACHE_PATH" ClippyFM/FocusReturn.swift Tests/FocusReturnChecks.swift -o .build/checks/FocusReturnChecks
.build/checks/FocusReturnChecks
