#!/usr/bin/env bash
# Record that a skill's current version has been uploaded to claude.ai.
# Usage: ./scripts/mark-uploaded.sh <skill-name>

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/skills-src"
LOG_FILE="$REPO_ROOT/.sync-log.tsv"

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <skill-name>" >&2
  echo "Example: $0 weekly-todo" >&2
  exit 1
fi

skill_name="$1"
src_file="$SRC_DIR/$skill_name/SKILL.md"

if [[ ! -f "$src_file" ]]; then
  echo "ERROR: $src_file not found." >&2
  exit 1
fi

# Read version stamp from SKILL.md (line like: <!-- version: 2026-05-12 -->)
version="$(grep -m1 '<!-- version:' "$src_file" | sed -E 's/.*version:[[:space:]]*([0-9-]+).*/\1/' || true)"

if [[ -z "$version" ]]; then
  echo "ERROR: no '<!-- version: YYYY-MM-DD -->' stamp found in $src_file" >&2
  echo "Add a line like '<!-- version: $(date +%Y-%m-%d) -->' right after the frontmatter." >&2
  exit 1
fi

now="$(date +%Y-%m-%dT%H:%M:%S)"

# Initialize log file with header if empty/missing.
if [[ ! -s "$LOG_FILE" ]]; then
  printf "skill\tversion_uploaded\tuploaded_at\n" > "$LOG_FILE"
fi

# Remove any existing entry for this skill, then append the new one.
tmp="$LOG_FILE.tmp"
awk -F'\t' -v s="$skill_name" 'NR==1 || $1!=s' "$LOG_FILE" > "$tmp"
printf "%s\t%s\t%s\n" "$skill_name" "$version" "$now" >> "$tmp"
mv "$tmp" "$LOG_FILE"

echo "Marked $skill_name as uploaded at version $version ($now)."
