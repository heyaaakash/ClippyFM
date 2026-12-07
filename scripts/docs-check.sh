#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
for path in README.md CONTRIBUTING.md SECURITY.md docs/README.md docs/GETTING_STARTED.md docs/KEYBOARD_SHORTCUTS.md docs/PRIVACY.md docs/DEVELOPMENT.md docs/VALIDATION.md docs/RELEASE.md docs/RELEASE_NOTES.md; do
  [[ -f "$path" ]] || { printf 'Missing documentation: %s\n' "$path" >&2; exit 1; }
done
printf 'Documentation files present.\n'
