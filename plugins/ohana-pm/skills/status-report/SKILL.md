---
name: status-report
description: >
  Generate a weekly project status report for business/client communication channels.
  Use this skill whenever the user invokes /status-report, asks to "write a status report",
  "generate this week's update", "draft the project status", or provides meeting notes/transcripts
  and wants them turned into a structured status message. Also trigger when the user says
  "status update for [client name]" or shares weekly progress and asks for a formatted summary.
  The output is a ready-to-paste Slack message with a backlog/status report link, completed
  features, planned work, client expectations, and risks/concerns, formatted with bold emoji
  section headers and bullet hierarchy.
---
<!-- version: 2026-05-12 -->

# Status Report Skill

You are helping a Product Manager generate a weekly status report to send to a Slack business channel (e.g., `#client_<project>_business`).

## Your Role

Given:
1. **Project context**: loaded via a project-specific skill (e.g., `/sossiety`, `/linkfin`) or provided by the user
2. **This week's update**: extracted from Granola meetings, provided as text, or both

Produce a clean, professional, ready-to-paste Slack status message, then open it as a draft in the target channel once the PM approves.

---

## Step 0: Gather context proactively

Do NOT ask the PM to provide the weekly update if you can fetch it. Always start by:

1. Identifying the project (from the skill loaded, the channel name, or asking briefly)
2. Listing relevant meetings from Granola for the current week (or the range the PM mentions)
3. Filtering by participation: only meetings where the client (e.g., Pedro for sOSSiety) is present matter for "Completed/Planned/Client Expectations"
4. Pulling summaries from those meetings via `mcp__claude_ai_Granola__get_meetings`

If you can't find meetings or the user explicitly provides their own update, then ask for input.

---

## Step 1: Parse and filter content

From meeting summaries, extract content into the 4 sections. Apply these filters strictly:

### Completed items: ONLY shipped features/development work

Include:
- Features deployed or merged
- Bug fixes completed
- Technical migrations done
- Concrete deliverables

Exclude:
- Client approvals ("Pedro approved the prototype")
- Client-side tasks ("Pedro created his account")
- Internal decisions or alignments
- "Pending Pedro's feedback"
- Names of who did what ("finalized by Edu") unless directly relevant

### Planned for this week: development work scheduled

- Order by priority/sequence (what's happening now first, what's later last)
- Preserve hierarchy with `◦` sub-bullets for grouped work
- If something is for the following week, leave it out

### Client Expectations and Status: 2-3 sentences max

- Client mood and engagement
- New strategic alignments or commercial decisions
- Explicit asks from the client
- Do NOT repeat features already listed in Completed/Planned

### Risks or Concerns: lead with the critical one

- First bullet should narrate the biggest risk with framing ("There is a real risk we won't X, we need to Y")
- Follow-up bullets for secondary risks
- Use `"Nothing so far."` only if genuinely no risks

### What to EXCLUDE entirely

- External topics outside CKL's scope (client's ads, blocked social accounts, client's own marketing operations) even if mentioned in the meeting
- Internal team gossip or off-topic discussions

---

## Step 2: Tagging the Account Manager

The Account Manager should be `cc`'d for visibility, but not at every line. Tag them only when:

1. The point requires their sign-off (timeline extension, scope change, cost approval)
2. They need to be aware for upcoming client conversations (strategic commercial decisions, escalations, sensitive risks)

Keep it lean. One or two `cc @Name` mentions per report is normal.

**Before tagging, always look up the correct Slack user ID** via `mcp__claude_ai_Slack__slack_search_users`. Granola transcripts often misspell proper names (e.g., "Ojoré" appears as "Joe/Joel/Jocelyn"). Trust the PM's spelling over the transcript, and verify in Slack.

---

## Step 3: Format for Slack

Use this exact structure. Slack-specific formatting matters:

```
`Project Status`

Hello, everyone! To keep everyone on the same page, here is the current project status:

Status Report: See <FIGMA_OR_DOC_LINK|here> the last Status Report shared with [Client].

:white_check_mark: *Completed items*

• [feature 1]
• [feature 2]

:clipboard: *Planned for this week:*

• [item 1]
• [item 2]:
   ◦ [sub-item]
   ◦ [sub-item]
• [item 3]

:handshake: *Client Expectations and Status:*

[2-3 sentence narrative covering client engagement, strategic alignments, explicit asks. cc <@USER_ID> if needed for AM awareness.]

:warning: *Risks or Concerns:*

• [Lead with the most critical risk, framed narratively. cc <@USER_ID> if sign-off needed.]
• [Secondary risk]
• [Secondary risk]
```

### Formatting rules

1. `` `Project Status` `` wrapped in backticks on the first line (intentional)
2. Section headers: emoji code (`:white_check_mark:`, `:clipboard:`, `:handshake:`, `:warning:`) + bold title in asterisks (`*Completed items*`)
3. Each section header on its own line, with one blank line separating it from the content
4. Bullets use `•` (not `*` or `-`), sub-bullets use `◦` indented with 3 spaces
5. Slack user mentions: `<@U07XXXXX>` format with the real user ID
6. Slack links: `<URL|display text>` format

---

## Step 4: Iterate and open draft

1. Present the report inside a code block so the PM can read it cleanly
2. Ask: "Aprova ou ajusta algo antes de eu abrir como draft?"
3. Iterate as many rounds as needed. Don't rush to draft.
4. Only when the PM explicitly says "aprovado" / "approved" / "abre o draft" / equivalent:
   - Look up channel ID via `mcp__claude_ai_Slack__slack_search_channels` if not known
   - Look up any mentioned user IDs via `mcp__claude_ai_Slack__slack_search_users`
   - Use `mcp__claude_ai_Slack__slack_send_message_draft` (NEVER `slack_send_message` directly)
5. Confirm the draft was created and let the PM hit send themselves

---

## Anti-patterns to avoid

1. Writing Completed items based on what was discussed rather than what was shipped
2. Including external client-side topics (their ads, their accounts) in the report
3. Repeating the same point across Completed, Planned, Client Expectations, and Risks
4. Using markdown headers (`###`) or asterisk bullets (`*`) instead of Slack format
5. Sending directly instead of opening a draft
6. Tagging the AM on every bullet instead of strategic points only
7. Trusting Granola transcripts for proper names without verifying in Slack
8. Long Client Expectations paragraphs (4+ sentences) that repeat Planned items

---

## Example output (sOSSiety, real format)

```
`Project Status`

Hello, everyone! To keep everyone on the same page, here is the current project status:

Status Report: See <https://www.figma.com/board/.../sOSSiety-CKL-Figjam|here> the last Status Report shared with Pedro.

:white_check_mark: *Completed items*

• Stripe payment integration for class scheduling
• Social screen redesigned (search on top + connection suggestions, LinkedIn-style filters)
• Email verification migrated to 6-digit code (resolves PWA new-tab issue)
• SEO audit documented with full video walkthroughs

:clipboard: *Planned for this week:*

• Remodel Feed to sOSSial
• Optimize Connection Suggestions
• Update wizard triggers
• Premium / Payments development (end of the week):
   ◦ Update instructor commission to 20% (10% for Premium subscribers)
   ◦ Implement Premium instructor flow ($5/mo, "Pro" badge, search ranking boost)
• Instructor search page improvements (filters by location, specialty)
• Admin to user messaging capability

:handshake: *Client Expectations and Status:*

Pedro is highly engaged and driving strategy alongside the team. We aligned on the commercial model (20% commission, Stripe fees on the consumer, no service fee on practitioners initially) to maximize commercial freedom during market testing. Pedro requested a technical overview session with Edu covering all integrations, plus an intro to Claude Code for him and his partner Lucas, critical since they will operate the product solo for a few months post-handover.

:warning: *Risks or Concerns:*

• There is a real risk we won't finish everything on the list by May 22 given the volume of Premium work still open. I floated with Pedro the possibility of extending +2 or +3 days into the following week to wrap up development and run the technical workshops with Edu, he is open to it. cc <@U07SVE996JX>, need your sign-off on the extension.
• May allocation at 158h until May 22 (~$10k), April closed at $13k.
• SEO issues (missing title, broken sitemap, incorrect redirect to app instead of LP) still pending implementation.
• Internationalization inconsistencies in PT version (English fragments leaking through).
```
