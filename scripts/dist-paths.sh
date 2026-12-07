#!/usr/bin/env bash
# Source from the repository root.
version="$(cat VERSION)"
build_number="$(cat BUILD_NUMBER)"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Invalid VERSION" >&2; exit 1; }
[[ "$build_number" =~ ^[0-9]+$ ]] || { echo "Invalid BUILD_NUMBER" >&2; exit 1; }
architecture="${CLIPPYFM_ARCH:-$(uname -m)}"
case "$architecture" in arm64|x86_64) ;; *) echo "Unsupported architecture: $architecture" >&2; exit 1;; esac
output_root="${CLIPPYFM_OUTPUT_ROOT:-$PWD/PrivateAssets}"
version_dir="$output_root/$version"
app_dir="$version_dir/apps/$architecture"
app="$app_dir/ClippyFM.app"
packages_dir="$version_dir/packages"
release_dir="$version_dir/release"
