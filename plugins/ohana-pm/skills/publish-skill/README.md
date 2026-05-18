# publish-skill

Publishes locally-developed skills (from `~/.claude/skills/<name>/`) to this repo with standardized pull requests using Conventional Commits.

## When to use

Phrases that activate the skill:

- "publica essa skill"
- "manda essa skill pro repo"
- "abre PR da skill X"
- "atualiza a skill Y no repo"
- "/publish-skill"

## How it works

The skill:

1. Identifies the local skill source under `~/.claude/skills/<name>/`.
2. Validates the SKILL.md (frontmatter, name consistency).
3. Locates this repo locally and runs sanity checks — clean working tree, current branch, any open PRs.
4. Generates a README if the skill doesn't have one yet.
5. Detects whether the change is a new skill (`feat`) or an update (`feat`/`fix`/`chore`).
6. Creates a standardized branch (`<type>/skill-<name>[-<slug>]`).
7. Copies files into `skills-src/<name>/` and runs the repo's `build.sh` to regenerate `plugins/ohana-pm/skills/<name>/`.
8. Commits with Conventional Commits, pushes, and opens a PR with a structured body.

Approval is required before each destructive step (branch creation, commit, push, PR open).

## Setup

- **GitHub CLI** (`gh`) authenticated.
- Local clone of this repo.
- Standard Unix tools (git, bash).

## Notes

- Never pushes directly to `main`.
- Never overwrites work in progress — detects open PRs and uncommitted changes before changing branches.
- PR descriptions and commit messages stay sober: no AI-generated trailers, no decorative emojis.
