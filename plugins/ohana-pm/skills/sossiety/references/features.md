# sOSSiety — Existing Features Reference

## Routing & Auth Model

### Route Access Table

| Route | Auth Required | Notes |
|---|---|---|
| `/` | No (redirects if logged in) | Landing / Index |
| `/profile/:username` | No | Any user's public profile — fully public |
| `/instructor-slots/:instructorUsername` | **No (public)** | Slot browser — public since SOS-270; gated actions trigger Auth Prompt |
| `/contact` | No | Contact form |
| `/terms-of-use` | No | Static page |
| `/privacy-policies` | No | Static page |
| `/auth/callback`, `/auth/error` | No | Auth flow |
| `/reset-password`, `/reset-password-sent` | No | Password reset flow |
| `/home` | Yes | Social feed |
| `/social` | Yes (lazy) | Alternate social entry |
| `/dashboard` | Yes | User dashboard |
| `/profile` | Yes | Own profile (MyJourney) |
| `/calendar` | Yes | User calendar |
| `/search` | Yes | Search |
| `/post/:postId` | Yes | Individual post |
| `/user/posts/:userId` | Yes | User's posts tab |
| `/user/connections/:userId` | Yes | Connections tab |
| `/user/achievements/:userId` | Yes | Achievements tab |
| `/user/recognitions/:userId` | Yes | Recognitions tab |
| `/user/statistics/:userId` | Yes | Statistics tab |
| `/messages` | Yes | Inbox |
| `/messages/new` | Yes | Start new conversation |
| `/messages/:id` | Yes | Conversation thread |
| `/invite-friend` | Yes | Referral form |
| `/quick-actions` | Yes | Feature Hub |
| `/settings` | Yes | Settings hub |
| `/settings/edit-profile` | Yes | Profile editing |
| `/settings/notifications` | Yes | Notification preferences |
| `/settings/instructor-tools` | Yes + `is_instructor` | Instructor tools landing |
| `/settings/instructor-tools/pricing` | Yes + `is_instructor` | Class value & currency |
| `/settings/instructor-tools/duration` | Yes + `is_instructor` | Class duration |
| `/settings/instructor-tools/schedule` | Yes + `is_instructor` | Working hours |
| `/video-review`, `/video-review/:videoId` | Yes | Video review pages |
| `/browse-instructors` | Yes | Roll Review — discover eligible instructors |
| `/request-roll-review/:instructorId` | Yes | Submit a roll review request |
| `/my-reviews` | Yes | Practitioner's review inbox |
| `/my-roll-reviews` | Yes + `is_instructor` | Instructor inbox |
| `/cancel-review/:videoId` | Yes | Cancel a submitted review |

### Route Guards
- **`ProtectedRoute`** — generic auth guard; unauthenticated → redirect to `/`
- **`InstructorRoute`** — auth + `is_instructor === true`
- **`PublicRoute`** — redirects logged-in users away from `/`
- **`PublicAccessRoute`** — passes through (used for static legal pages)

---

## Class Scheduling System

### How It Works (Current)

- 1 student ↔ 1 instructor per class request
- 14-day rolling window of available slots
- Slots are calculated dynamically (not stored): working hours + duration config minus already-booked slots and past times
- Students request a specific slot; instructor approves or denies
- Instructor slot page is **public** — unauthenticated users can browse but actions trigger an Auth Prompt

### Key Database Tables

**`class_scheduling_requests`**
```
id, instructor_id, student_id,
requested_date, requested_start_time, requested_end_time,
status (pending | approved | denied | expired | cancelled),
message, expires_at (NOW + 7 days)
UNIQUE(instructor_id, student_id, requested_date, requested_start_time)
```

**`instructor_agenda_config`**
```
instructor_id,
working_days TEXT[],
working_hours JSONB,      -- single start/end object (no broken intervals yet)
default_duration INTEGER,
class_value DECIMAL(10,2),
currency TEXT,
is_public BOOLEAN
```

**`profiles`**
```
id, username, full_name, avatar_url, belt_rank, is_instructor,
bio, location, interests, techniques,
accept_roll_reviews BOOLEAN  -- gates Roll Review eligibility
```

**`app_settings`** — per-user settings (language, notification preferences)

### Class Request Statuses

| Status | Meaning |
|---|---|
| `pending` | Student submitted, awaiting instructor response |
| `approved` | Instructor accepted |
| `denied` | Instructor rejected |
| `expired` | No response within 7 days |
| `cancelled` | Student cancelled before response |

### Instructor Agenda Config — Current Limitations

- Working hours is still a **single start/end object** — no broken-interval support yet (e.g., 08h–12h + 14h–18h)
- Now configured via dedicated pages under `/settings/instructor-tools/*` (modal migration done)
- Broken-interval support remains a known gap

---

## Roll Review System

### Concept

Practitioners record training videos and request reviews from black-belt instructors who opted in. Instructors record annotated feedback (timestamped notes / drawings) on the video and return it.

### Eligibility

- Only **black-belt** instructors with `accept_roll_reviews = true` and not paused appear in `/browse-instructors`
- No belt-rank restriction on practitioners requesting

### Key Database Tables

**`training_videos`** — uploaded videos awaiting / under review (uploader, owner, instructor, status, urls)

**`video_annotations`** — timestamped annotations authored by the instructor

### Notable Hooks
- `useTrainingVideos` — fetch / submit training videos
- `useInstructorReviews` — instructor inbox state
- `useVideoAnnotations` — annotation CRUD
- `useRollReviewSettings` — instructor preferences (accept toggle, pause)
- `useCountdown` — request expiration UX

### Push Notifications
- Edge function: `send-roll-review-push`
- Cron-driven reminders for pending reviews (see migrations `20260410000002_*` and `20260414*_*`)

### Related Specs
- SOS-289 → SOS-297 (search instructors, request, inboxes, push, settings, cancel)
- SOS-298: Feature Hub bottombar entry
- SOS-313: Find instructors redesign

---

## Settings Architecture (Current — Live)

Settings is now a centralized hub at `/settings` (replaced scattered modals). Implemented in SOS-272 → SOS-276.

| Path | Purpose |
|---|---|
| `/settings` | Hub: Profile / Notifications / Instructor Tools / Subscription |
| `/settings/edit-profile` | Name, photo, bio, interests, techniques, account-type toggle |
| `/settings/notifications` | Per-event push notification toggles |
| `/settings/instructor-tools` | Instructor-only landing |
| `/settings/instructor-tools/pricing` | Class value + currency |
| `/settings/instructor-tools/duration` | Default class duration |
| `/settings/instructor-tools/schedule` | Working days + hours |

The "Subscription" hub section is reserved for the upcoming Stripe/Premium epic (see roadmap.md).

---

## Notifications

- Push via **OneSignal** + custom `AuthenticatedPushManager`
- PWA service worker active (was previously disabled — re-enabled with unified SW design)
- Triggered by:
  - Class request received / approved / denied
  - Roll Review request received / completed / expiring
  - New direct message
  - Post-training prompt (`send-post-training-push`)
  - Connection request, post engagement
- Edge functions handling pushes: `send-class-request-push`, `send-roll-review-push`, `send-message-push`, `send-post-training-push`, `notifications`

---

## i18n

- Provider: `I18nProvider` in `src/contexts/I18nContext.tsx`
- Locales in `src/locales/` (PT default, EN secondary)
- All user-facing strings should be localized when writing new features

---

## Key Source Files

| File | Purpose |
|---|---|
| `src/App.tsx` | Route definitions, auth/instructor guards, providers tree |
| `src/contexts/AuthContext.tsx` | Auth state, Supabase session management |
| `src/contexts/I18nContext.tsx` | Language switching |
| `src/contexts/RealtimeContext.tsx` | Supabase realtime subscriptions |
| `src/components/routes/InstructorRoute.tsx` | Instructor-only route guard |
| `src/pages/InstructorSlots.tsx` | Public slot browser + booking |
| `src/pages/UserProfile.tsx` | Public user/instructor profile |
| `src/pages/Settings.tsx` + `src/pages/settings/**` | Settings hub and sub-pages |
| `src/features/roll-review/**` | Roll Review feature module |
| `src/features/quick-actions/**` | Feature Hub |
| `src/features/calendar/**` | Calendar feature module |
| `src/hooks/useClassRequests.ts` | RPCs: create, approve, deny, list class requests |
| `src/hooks/useInstructorSlots.ts` | Dynamic slot calculation |
| `src/index.css` + `src/styles/` | Global styles + design tokens |
| `tailwind.config.ts` | Custom palette (sossiety.red, sossiety.blue, sossiety.grey) |
| `vite.config.ts` | Vite config — port 8080, PWA active |
| `supabase/migrations/` | 389+ migration files |
| `supabase/functions/` | 52 Edge Functions |
| `specs/` | Specs for Roll Review, Settings family, bug fixes |
| `specifications/` | Stripe/monetization specs (SOS-301+) |
| `prototype/` | HTML prototypes for design review |
