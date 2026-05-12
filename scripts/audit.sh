#!/usr/bin/env bash
# Show sync status of all skills:
#   - current version (from <!-- version: --> stamp in skills-src/<name>/SKILL.md)
#   - last version uploaded to claude.ai cloud (from .sync-log.tsv)
#   - status: in-sync / needs-upload / missing-stamp

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/skills-src"
LOG_FILE="$REPO_ROOT/.sync-log.tsv"

read_version() {
  local file="$1"
  grep -m1 '<!-- version:' "$file" 2>/dev/null | sed -E 's/.*version:[[:space:]]*([0-9-]+).*/\1/' || true
}

read_uploaded() {
  local skill="$1"
  [[ -f "$LOG_FILE" ]] || { echo ""; return; }
  awk -F'\t' -v s="$skill" '$1==s {print $2; exit}' "$LOG_FILE"
}

printf "%-25s %-12s %-12s %s\n" "SKILL" "LOCAL" "UPLOADED" "STATUS"
printf "%-25s %-12s %-12s %s\n" "-----" "-----" "--------" "------"

for skill_dir in "$SRC_DIR"/*/; do
  [[ -d "$skill_dir" ]] || continue
  skill_name="$(basename "$skill_dir")"
  src_file="$skill_dir/SKILL.md"

  [[ -f "$src_file" ]] || continue

  local_version="$(read_version "$src_file")"
  uploaded_version="$(read_uploaded "$skill_name")"

  if [[ -z "$local_version" ]]; then
    status="missing-stamp"
  elif [[ -z "$uploaded_version" ]]; then
    status="never-uploaded"
  elif [[ "$local_version" == "$uploaded_version" ]]; then
    status="in-sync"
  else
    status="NEEDS UPLOAD"
  fi

  printf "%-25s %-12s %-12s %s\n" "$skill_name" "${local_version:--}" "${uploaded_version:--}" "$status"
done
