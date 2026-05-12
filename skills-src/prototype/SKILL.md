---
name: prototype
description: >
  Generates and updates HTML prototypes for any product or project — use this skill whenever
  the user asks to create, update, or extend a prototype, wireframe, or screen mockup, even if
  they don't say the word "prototype". Also use when the user wants to define or set up the
  visual guidelines (design system) for a new product before prototyping. Supports mobile and
  web frames, reads project design systems automatically, splits files by actor when needed,
  and applies UX best practices including persona-first thinking, state definitions, and visual
  consistency across all screens. Works for any project — with or without an existing design system.
---
<!-- version: 2026-05-12 -->

# Prototype Skill

Two modes — identify which one applies before doing anything else:

- **Mode A: Setup** — User wants to define visual guidelines for a new product (no design system yet)
- **Mode B: Generate** — User wants to prototype screens for an existing or just-defined project

---

## Mode A: Design System Setup

Use this mode when no `design-system.html` exists for the project yet, or when the user asks to define the visual identity of a new product.

Ask the user these questions (all at once, not one by one):

1. What are the main brand colors? (primary action color, background, accent — hex values or descriptions like "deep navy")
2. Dark or light theme?
3. What feeling should this product convey, and who is it for? (e.g. "modern and trustworthy for agribusiness managers", "bold and energetic for a BJJ community app", "clean and minimal for a B2B SaaS dashboard")
4. Mobile-first, web-first, or both?

From the answers, derive a complete token set following this structure:

```css
:root {
  /* Backgrounds */
  --color-bg: ;
  --color-surface: ;
  --color-card: ;
  --color-input: ;

  /* Primary */
  --color-primary: ;
  --color-primary-hover: ;
  --color-primary-light: ;
  --color-primary-dark: ;
  --color-primary-surface: ; /* primary at ~8% opacity */
  --color-primary-border: ;  /* primary at ~25% opacity */

  /* Secondary */
  --color-secondary: ;
  --color-secondary-light: ;

  /* Text */
  --color-text: ;
  --color-text-muted: ;
  --color-text-subtle: ;
  --color-border: ;

  /* Status */
  --color-success: ;
  --color-warning: ;
  --color-error: ;

  /* Radius */
  --radius-sm: 4px;
  --radius-md: 8px;
  --radius-lg: 12px;
  --radius-xl: 16px;
  --radius-full: 9999px;
}
```

Add the `PROTOTYPE_CONFIG` block based on their answers:

```html
<!-- PROTOTYPE_CONFIG
  frame: mobile | web | both
  theme: dark | light
  default_frame: mobile | web
-->
```

Document the derived tokens as a `<!-- DERIVED TOKENS -->` comment block at the top of any generated file so the user can extract and reuse them. Then proceed to Mode B.

---

## Mode B: Screen Generation

### Step 1 — Resolve design system

Look for the project's design system file:
<!-- IF:cli -->
`~/.claude/skills/[project-name]/design-system.html`
<!-- ENDIF -->
<!-- IF:cloud -->
`/mnt/skills/user/[project-name]/design-system.html`
<!-- ENDIF -->

If found, extract from it:
- `PROTOTYPE_CONFIG` block → determines frame type and theme
- CSS tokens → override the `:root` block in the base template
- Font families → inject into `<head>`
- Component patterns → use as reference for card, badge, button styles

If not found → run Mode A first.

**Frame selection:**
- `frame: mobile` → use `base-template-mobile.html`
- `frame: web` → use `base-template-web.html`
- `frame: both` → use `default_frame` value
- Invoke `frame:` always overrides the design system default

### Step 2 — Read project context (if available)

Look for the project's SKILL.md and read it for product terminology, personas, and core flows. If it doesn't exist, use the description from the invoke.
<!-- IF:cli -->
Path: `~/.claude/skills/[project-name]/SKILL.md`
<!-- ENDIF -->
<!-- IF:cloud -->
Path: `/mnt/skills/user/[project-name]/SKILL.md`
<!-- ENDIF -->

### Step 3 — Read the base template

Read the correct template from:
<!-- IF:cli -->
- `~/.claude/skills/prototype/base-template-mobile.html`
- `~/.claude/skills/prototype/base-template-web.html`
<!-- ENDIF -->
<!-- IF:cloud -->
- `/mnt/skills/user/prototype/base-template-mobile.html`
- `/mnt/skills/user/prototype/base-template-web.html`
<!-- ENDIF -->

Never regenerate the shell. Always copy and extend.

### Step 4 — Read conventions

<!-- IF:cli -->
Read `~/.claude/skills/prototype/conventions.md` before writing any screen.
<!-- ENDIF -->
<!-- IF:cloud -->
Read `/mnt/skills/user/prototype/conventions.md` before writing any screen.
<!-- ENDIF -->

### Step 5 — Reason through UX before writing code

For each screen in the invoke, answer internally before coding:

**Persona & goal**
- Who is this user? What are they trying to accomplish on this screen?
- What is the shortest path to that goal?
- What would frustrate or confuse them here?

**Flow mapping**
- How does the user arrive at this screen?
- Where do they go after each possible action?
- Does every screen have at least one clear exit?
- Flag dead ends in the sidebar label with ⚠️

**States**
Identify which states are relevant for this screen, then generate only those:
| State | Generate when |
|---|---|
| Default | Always |
| Empty | Screen shows a list or data that could be absent |
| Error | An action on this screen can fail |
| Success | An action completes on this screen |
| Loading | Only if explicitly requested |

**Consistency check**
Before writing screen N, verify: does it use the same card, badge, button, and typography patterns as screens 1 through N-1?

### Step 6 — Generate

- Copy base template
- Inject tokens into `:root`
- Inject fonts into `<head>`
- Build screens in order
- Sidebar labels: `A: Screen Name — State ✓` or `B: Screen Name ⚠️`
- Output to path from invoke
- If screens > 8, split by actor automatically and tell the user which files were created

### Step 7 — Preview & Approval

After writing the file:

1. Open it in the browser: `open <output-path>`
2. Ask the user: **"Does this look good? Should I send it to Figma?"**
3. Wait for explicit confirmation before proceeding. Do not export automatically.

### Step 8 — Figma Export (only after user confirms)

If the user confirms, export to Figma using this flow:

**Prepare the file:**
- Add the capture script tag right after the Google Fonts `<link>` in `<head>`:
  ```html
  <script src="https://mcp.figma.com/mcp/html-to-design/capture.js" async></script>
  ```
- Leave this script in the file permanently (it enables the re-capture toolbar).

**Start local server:**
```bash
# Check if port 3000 is already in use
lsof -i :3000

# If not running, start it from the output file's directory
npx http-server <output-dir> -p 3000 --silent &
```

**Generate capture ID and send to Figma:**

1. Call `mcp__figma__generate_figma_design` with no arguments first — this returns available files and plan options.
2. If the user provided a Figma URL, extract `fileKey` and `nodeId` from it:
   - URL format: `figma.com/design/<fileKey>/...?node-id=<int>-<int>`
   - Convert nodeId separator: `10218-114` → `10218:114`
3. Call again with:
   ```
   outputMode: "existingFile"
   fileKey: <extracted>
   nodeId: <extracted, with ":" separator>
   ```
4. This returns a `captureId` and the exact `open` command to run. Execute it:
   ```bash
   open "http://localhost:3000/<filename>.html#figmacapture=<id>&figmaendpoint=<encoded>&figmadelay=1000"
   ```
5. Poll by calling `mcp__figma__generate_figma_design` with `captureId` every 5 seconds until status is `completed`.

If the user hasn't provided a Figma URL, ask for it before starting this flow.

---

## Invoke format

```
/prototype

project: [project-name]           required
actor: [role]                      required
output: [file path]                required
screens:
  A: [Name] — [state/description]
  B: [Name] — [state/description]
rules:
  - [business rule]

# Optional overrides:
frame: [mobile | web]              overrides design system default
persona: [description]             use if no project skill exists
figma: [Figma file URL]            if provided, used for Step 8 export
```

---

## Hard rules

- Never hardcode colors — always use `var(--color-*)` tokens
- Never regenerate the base template shell from scratch
- Never use SVG avatars — use `.avatar` divs with 2-letter initials
- Never exceed 600 lines per output file — split if needed
- Never introduce a visual pattern that doesn't exist in earlier screens
- Never add HTML comments in the generated output
- Never add animations unless explicitly requested
- Never ask questions if the invoke has all required fields
- Never export to Figma without explicit user approval after preview
