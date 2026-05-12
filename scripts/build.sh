#!/usr/bin/env bash
# Build skills from skills-src/ into:
#   - plugins/ohana-pm/skills/      (CLI variant, committed to repo, distributed via plugin)
#   - dist/cloud/<skill>/           (cloud variant, gitignored, source for .skill zips)
#
# For each SKILL.md in skills-src/<name>/:
#   1. Check optional <!-- environments: cli,cloud --> marker (default: both).
#      Skills marked only for one env are not rendered for the other.
#   2. Strip blocks not belonging to the current environment:
#      - For CLI build: removes <!-- IF:cloud -->...<!-- ENDIF --> blocks
#      - For cloud build: removes <!-- IF:cli -->...<!-- ENDIF --> blocks
#      - Also strips the <!-- IF:X --> and <!-- ENDIF --> markers themselves
#   3. Strip the <!-- environments: --> marker line itself.
#   4. Substitute placeholders ({{KEY}}) using values from envs/<env>.env.
#   5. Copy any sibling files/folders (references/, assets/, scripts/) verbatim.

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$REPO_ROOT/skills-src"
ENVS_DIR="$REPO_ROOT/envs"
CLI_OUT="$REPO_ROOT/plugins/ohana-pm/skills"
CLOUD_OUT="$REPO_ROOT/dist/cloud"

# Read the <!-- environments: ... --> marker from a SKILL.md. Defaults to "cli,cloud" if missing.
get_environments() {
  local file="$1"
  local line
  line="$(grep -m1 '<!-- environments:' "$file" 2>/dev/null || true)"
  if [[ -z "$line" ]]; then
    echo "cli,cloud"
  else
    # Extract the comma-separated list after "environments:"
    echo "$line" | sed -E 's/.*environments:[[:space:]]*([a-zA-Z,[:space:]]+)[[:space:]]*-->.*/\1/' | tr -d ' '
  fi
}

# Render one skill for one environment.
# Args: <env_name> <src_skill_md> <out_skill_md>
render() {
  local env="$1"
  local src="$2"
  local out="$3"

  mkdir -p "$(dirname "$out")"

  # Step 1: strip conditional blocks not matching this environment + the environments marker line.
  awk -v env="$env" '
    /^<!-- environments:/ { next }
    /^<!-- IF:/ {
      tag = $0
      sub(/^<!-- IF:/, "", tag)
      sub(/ -->$/, "", tag)
      in_block = (tag == env) ? "keep" : "skip"
      next
    }
    /^<!-- ENDIF -->/ {
      in_block = ""
      next
    }
    {
      if (in_block == "skip") next
      print
    }
  ' "$src" > "$out.tmp"

  # Step 2: substitute placeholders.
  local env_file="$ENVS_DIR/$env.env"
  local sed_args=()
  while IFS='=' read -r key value; do
    [[ -z "$key" || "$key" =~ ^[[:space:]]*# ]] && continue
    sed_args+=("-e" "s|{{$key}}|$value|g")
  done < "$env_file"

  if [[ ${#sed_args[@]} -gt 0 ]]; then
    sed "${sed_args[@]}" "$out.tmp" > "$out"
  else
    mv "$out.tmp" "$out"
  fi
  rm -f "$out.tmp"
}

# Copy non-SKILL.md siblings (references/, assets/, scripts/, archive.py, etc.) verbatim.
copy_extras() {
  local src_dir="$1"
  local dst_dir="$2"
  for entry in "$src_dir"*; do
    local fname
    fname="$(basename "$entry")"
    [[ "$fname" == "SKILL.md" ]] && continue
    if [[ -d "$entry" ]]; then
      cp -R "$entry" "$dst_dir/"
    elif [[ -f "$entry" ]]; then
      cp "$entry" "$dst_dir/"
    fi
  done
}

# Reset output dirs.
mkdir -p "$CLI_OUT" "$CLOUD_OUT"
find "$CLI_OUT" -mindepth 1 -maxdepth 1 -type d -exec rm -rf {} +
find "$CLOUD_OUT" -mindepth 1 -maxdepth 1 -type d -exec rm -rf {} +

cli_count=0
cloud_count=0
skipped=()

for skill_dir in "$SRC_DIR"/*/; do
  [[ -d "$skill_dir" ]] || continue
  skill_name="$(basename "$skill_dir")"

  if [[ ! -f "$skill_dir/SKILL.md" ]]; then
    echo "  skip: $skill_name (no SKILL.md)" >&2
    skipped+=("$skill_name (no SKILL.md)")
    continue
  fi

  envs="$(get_environments "$skill_dir/SKILL.md")"
  built_envs=()

  if [[ ",$envs," == *,cli,* ]]; then
    mkdir -p "$CLI_OUT/$skill_name"
    render cli "$skill_dir/SKILL.md" "$CLI_OUT/$skill_name/SKILL.md"
    copy_extras "$skill_dir" "$CLI_OUT/$skill_name"
    built_envs+=("cli")
    cli_count=$((cli_count + 1))
  fi

  if [[ ",$envs," == *,cloud,* ]]; then
    mkdir -p "$CLOUD_OUT/$skill_name"
    render cloud "$skill_dir/SKILL.md" "$CLOUD_OUT/$skill_name/SKILL.md"
    copy_extras "$skill_dir" "$CLOUD_OUT/$skill_name"
    built_envs+=("cloud")
    cloud_count=$((cloud_count + 1))
  fi

  printf "  built: %-25s [%s]\n" "$skill_name" "$(IFS=,; echo "${built_envs[*]}")"
done

echo
echo "Built $cli_count CLI skill(s)   -> $CLI_OUT"
echo "Built $cloud_count cloud skill(s) -> $CLOUD_OUT"
if [[ ${#skipped[@]} -gt 0 ]]; then
  echo "Skipped: ${skipped[*]}"
fi
