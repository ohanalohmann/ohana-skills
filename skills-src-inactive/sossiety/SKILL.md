---
name: sossiety
description: >
  Provides complete product and project context for sOSSiety — a BJJ (Brazilian Jiu-Jitsu)
  community app for practitioners and instructors. Use this skill when the user invokes /sossiety
  or asks to work in the context of the sOSSiety product. Loads essential PM-level context:
  product vision, current status, target audience, core features, design system, tech stack,
  Jira board, and planned epics — without requiring codebase review.
---
<!-- version: 2026-05-12 -->

# sOSSiety — Product Context for PMs

## Product in One Line

sOSSiety is a **global BJJ community app** where practitioners share their journey, track progress, connect with the community, request Roll Reviews from black-belt instructors, and — for instructors — manage and monetize private classes.

## Current Status

**Live / Active development.** The app is deployed and being tested with real users inside the client's academy. Google Ads are running at low spend to test acquisition. No public launch yet. The client (Pedro) is the product owner; Cheesecakelabs is the development team.

## The Problem Being Solved

| Problem | Who it affects |
|---|---|
| No dedicated place for the BJJ community to connect and share their journey | All practitioners |
| Instructors have no structured, non-awkward way to offer and manage private classes | Instructors |
| Private classes are expensive and inaccessible for many students | Students |
| Practitioners outside top-tier academies have no way to get expert feedback on their rolls | Practitioners |
| Instructors rely on word-of-mouth or social posts to attract leads — which feels uncomfortable | Instructors |

## Target Audiences

1. **Practitioners / Students** — Train BJJ, want to track progress, connect with community, get expert feedback on rolls, access private instruction
2. **Instructors** — Teach BJJ, want a professional tool to manage agenda, review student videos, and attract private students without active self-promotion

## Core Feature Areas (Current)

### Social Layer
- User profiles (photo, bio, belt rank, academy, interests, techniques)
- Post feed (text + photo posts, likes, comments)
- Connection system (follow/connect with other practitioners)
- Direct messaging — full conversation threads (`/messages`, `/messages/:id`, `/messages/new`)
- Recognition system

### Class Scheduling (Instructor Tools)
- **Public agenda**: instructor sets working hours, slot duration, and class value — visible to anyone (route is public since SOS-270)
- **Class scheduling requests**: students request specific slots, instructor approves/denies
- **Agenda config** (now under Settings → Instructor Tools): working days, time ranges, class duration, price, currency, visibility toggle

### Roll Review (Live)
- Practitioners request video reviews from black-belt instructors who opted in
- Instructor records annotations on the video; student receives the reviewed video
- Pages: `/browse-instructors`, `/request-roll-review/:instructorId`, `/my-reviews`, `/my-roll-reviews` (instructor inbox), `/cancel-review/:videoId`
- Video annotations feature: timestamped notes/markers on training videos
- Push notifications for request lifecycle events
- Backed by `training_videos` and `video_annotations` tables

### Account Settings (Live)
- Centralized `/settings` hub replaces previously scattered modals
- Sub-pages: `/settings/edit-profile`, `/settings/notifications`, `/settings/instructor-tools` (with `/pricing`, `/duration`, `/schedule` sub-routes)
- Instructor-only routes guarded by `InstructorRoute`

### Quick Actions
- Hub at `/quick-actions` and `/quick-actions` Feature Hub bottombar (SOS-298) — central entry point for major features

### Notifications
- Push notifications via OneSignal for class requests, roll review lifecycle, messages, post-training prompts
- PWA active (`PWAWrapper` + `AuthenticatedPushManager`)

### Auth & Profiles
- Email/password auth via Supabase
- Profile type: `is_instructor` boolean (toggle between instructor and practitioner)
- App settings per user stored in `app_settings` table
- Internationalization (i18n): PT / EN, via `I18nProvider` and `src/locales/`

## Design System

| Token | Value |
|---|---|
| Background | `#160C0C` |
| Surface / Cards | `#2C2E32` |
| Primary Red | `#CB4141` / `#E05A5A` |
| Gradient | `linear-gradient(135deg, #9E2E2E, #CB4141, #E05A5A)` |
| Typography | Inter (primary), Poppins, Roboto, Lora |
| Corner radius | Rounded cards, pill buttons |

## Tech Stack (PM-level)

| Layer | Technology |
|---|---|
| Frontend | React 18 + TypeScript + Vite + TailwindCSS |
| Architecture | `src/pages/` (route entry points) + `src/features/` (cross-page feature modules: roll-review, quick-actions, calendar, social, profile, search, home) |
| Backend | Supabase (PostgreSQL + Edge Functions + Auth + RLS) |
| Serverless | 52 Supabase Edge Functions (Deno) |
| Migrations | 389+ files in `supabase/migrations/` |
| Push Notifications | OneSignal |
| i18n | Custom `I18nProvider` (PT/EN) |
| E2E | Cypress |
| Unit/Integration | Vitest |
| Dev server | Vite on port **8080** |
| Functions server | `supabase functions serve` on port **54321** |

## Project Info

| Info | Value |
|---|---|
<!-- IF:cli -->
| Repo | `~/Documents/GitHub/sossiety` |
<!-- ENDIF -->
| GitHub | `github.com/CheesecakeLabs/sossiety` |
| Jira Project | **SOS** — `cheesecakelabs.atlassian.net` |
| Cloud ID | `b9e91038-c35a-4c0e-9326-f49612307864` |
| Client | Pedro (product owner) |
| Dev team | Edu (frontend lead), Matheus, Ohana (PM) |

## Spec Conventions

Two spec folders coexist in the repo — read both when researching:

| Folder | Purpose |
|---|---|
| `specs/` | Earlier specs: Account Settings family (SOS-272–276), Roll Review family (SOS-289–298), bug fixes, UX improvements |
| `specifications/` | Newer Stripe/monetization specs (SOS-301–311) plus class slots redesigns (SOS-312–313) |
| `prototype/` | HTML prototypes generated for design review before specs are written |

When writing or updating a spec, match the format of recent files in the same folder.

---

## Reference Files

For deeper dives, read the following as needed:

- **[features.md](references/features.md)** — Detailed breakdown of live features: full route table with auth guards, class scheduling system, Roll Review system, key database tables, settings architecture, and current UX constraints. Read this when writing specs, evaluating feasibility, or understanding constraints.
- **[roadmap.md](references/roadmap.md)** — Currently planned epics: Stripe/Premium subscription family (SOS-301–311), Shared Class concept (status TBD), and other open initiatives. Read this when discussing future work or scoping.
