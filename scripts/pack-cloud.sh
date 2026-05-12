#!/usr/bin/env bash
# Generate .skill zips ready for manual upload to claude.ai.
# Each zip contains a single skill folder (e.g. weekly-todo/SKILL.md).
#
# Run after ./scripts/build.sh.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CLOUD_DIR="$REPO_ROOT/dist/cloud"
ZIPS_DIR="$REPO_ROOT/dist/zips"

if [[ ! -d "$CLOUD_DIR" ]]; then
  echo "ERROR: $CLOUD_DIR not found. Run ./scripts/build.sh first." >&2
  exit 1
fi

rm -rf "$ZIPS_DIR"
mkdir -p "$ZIPS_DIR"

count=0
for skill_dir in "$CLOUD_DIR"/*/; do
  [[ -d "$skill_dir" ]] || continue
  skill_name="$(basename "$skill_dir")"
  zip_path="$ZIPS_DIR/$skill_name.skill"

  # Zip from the parent so the archive contains "<skill_name>/SKILL.md" (matches claude.ai export format).
  (cd "$CLOUD_DIR" && zip -qr "$zip_path" "$skill_name")
  echo "  packed: $zip_path"
  count=$((count + 1))
done

echo
echo "Packed $count skill(s) into $ZIPS_DIR."
echo
echo "Next step: upload the .skill files in $ZIPS_DIR to claude.ai (Skills panel -> +)."
echo "After uploading, run: ./scripts/mark-uploaded.sh <skill-name>"

# Open the zips folder in Finder for convenience.
if command -v open >/dev/null 2>&1; then
  open "$ZIPS_DIR"
fi
