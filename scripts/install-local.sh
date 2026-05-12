#!/usr/bin/env bash
# Install the built CLI variant into ~/.claude/skills/ via symlinks.
# Using symlinks means edits to the repo are reflected immediately after a rebuild.
#
# Run after ./scripts/build.sh.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILT_DIR="$REPO_ROOT/plugins/ohana-pm/skills"
TARGET_DIR="$HOME/.claude/skills"

if [[ ! -d "$BUILT_DIR" ]]; then
  echo "ERROR: $BUILT_DIR not found. Run ./scripts/build.sh first." >&2
  exit 1
fi

mkdir -p "$TARGET_DIR"

count=0
for skill_dir in "$BUILT_DIR"/*/; do
  [[ -d "$skill_dir" ]] || continue
  skill_name="$(basename "$skill_dir")"
  target="$TARGET_DIR/$skill_name"

  # If target exists and is NOT a symlink we manage, refuse to overwrite.
  if [[ -e "$target" && ! -L "$target" ]]; then
    echo "  skip: $skill_name (real directory exists at $target — move/delete it first)" >&2
    continue
  fi

  # Replace any existing symlink with a fresh one pointing at the built dir.
  rm -f "$target"
  ln -s "${skill_dir%/}" "$target"

  echo "  linked: $target -> ${skill_dir%/}"
  count=$((count + 1))
done

echo
echo "Installed $count skill(s) as symlinks into $TARGET_DIR."
