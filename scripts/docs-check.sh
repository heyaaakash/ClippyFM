#!/usr/bin/env bash
set -euo pipefail

# Simple docs check: ensure only the allowed canonical docs are present in docs/
ALLOWED=(
  "FUNCTIONALITY.md"
  "KEYBOARD_SHORTCUTS.md"
  "PREFERENCES_UI_GUIDE.md"
  "README.md"
  "GETTING_STARTED.md"
  "CONTRIBUTING.md"
)

cd "$(dirname "$0")"/.. || exit 1
DOCS_DIR="docs"

found=0
bad_files=()
for f in "$DOCS_DIR"/*; do
  name=$(basename "$f")
  # skip directories
  if [ -d "$f" ]; then
    # allow archived dir only if empty
    if [ "$name" = "archived" ]; then
      # if archived contains any files, fail
      if [ -n "$(ls -A "$f")" ]; then
        bad_files+=("docs/archived/ contains files — remove permanently or move out of docs/")
      fi
      continue
    fi
    bad_files+=("$name (unexpected directory)")
    continue
  fi
  ok=0
  for a in "${ALLOWED[@]}"; do
    if [ "$name" = "$a" ]; then
      ok=1
      break
    fi
  done
  if [ $ok -ne 1 ]; then
    bad_files+=("$name")
  fi
done

if [ ${#bad_files[@]} -ne 0 ]; then
  echo "Unexpected files or directories found in docs/:"
  for bf in "${bad_files[@]}"; do
    echo " - $bf"
  done
  echo "\nPlease keep documentation canonical and update docs/README.md or docs/FUNCTIONALITY.md instead of adding duplicate docs. See docs/CONTRIBUTING.md for guidance."
  exit 2
fi

echo "Docs check passed: only canonical docs present."
