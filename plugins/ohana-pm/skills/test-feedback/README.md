# test-feedback

PM QA review automation. Cross-references Jira specs against codebase and/or test videos, drafts feedback comments in standardized tone, and posts them to cards on approval.

## When to use

Phrases that activate the skill:

- "testei a feature X"
- "compila feedback de SOS-XXX"
- "review do épico Z"
- "/test-feedback"
- Drop videos/screenshots together with a Jira card key

## How it works

The skill asks which of three modes to run:

1. **Code only** — audits implementation against the spec
2. **Code + Videos** — full audit, cross-references implementation + visual evidence
3. **Videos only** — compares videos against the spec without diving into code

After choosing the mode, the skill pulls the relevant Jira specs, optionally extracts frames from videos, spawns parallel sub-agents to audit the codebase per acceptance criterion, filters minor refinements, drafts comments matching the user's PM tone, and posts after approval.

## Setup

- **ffmpeg** (recommended): `brew install ffmpeg` — faster video frame extraction. The skill falls back to a bundled Swift script if ffmpeg is not available.
- **Jira access** via Atlassian MCP.
- **Git worktree must be up to date** with the relevant branch — the skill checks and prompts if behind.

## Notes

- Always asks for approval before posting comments to Jira.
- Filters minor copy/cosmetic items by default; surfaces only items that affect UX or user mental model.
- Comments don't include placeholder text like "Evidence:" — evidence is attached manually after posting.
