#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for script in scripts/*.sh; do bash -n "$script"; done
plutil -lint ClippyFM/Info.plist scripts/distribution.entitlements
bash scripts/docs-check.sh
./scripts/test.sh
git diff --check
printf 'Repository checks passed. App build and runtime checks are separate.\n'
