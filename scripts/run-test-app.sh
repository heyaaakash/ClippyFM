#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
source scripts/dist-paths.sh
./scripts/build-test-app.sh
open -n "$version_dir/test/$architecture/ClippyFM Test.app"
