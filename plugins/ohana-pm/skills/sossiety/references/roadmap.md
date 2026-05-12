# sOSSiety — Planned Features & Roadmap

Last reviewed: 2026-04-28

## Recently Shipped (no longer "planned")

These were on previous roadmaps and are now live. Listed here as a reminder so we don't re-plan them:

- **Account Settings** (`/settings` hub) — SOS-272 → SOS-276. See [features.md](features.md#settings-architecture-current--live).
- **Public Instructor Profile / Instructor Slots** (SOS-270) — `/instructor-slots/:instructorUsername` is fully public.
- **Roll Review** — SOS-289 → SOS-298 (whole epic shipped, including Feature Hub bottombar).

## 1. Stripe / Premium Monetization (Active Planning)

**Status:** Specs written, not yet implemented. Eleven specs are split across the `specifications/` folder in the repo.

| Spec | Topic |
|---|---|
| SOS-301 | Stripe integration foundation |
| SOS-302 | Implement commission |
| SOS-303 | Paid review checkout |
| SOS-304 | Payment-gated upload |
| SOS-305 | Payment lifecycle management |
| SOS-306 | Instructor onboarding (Stripe) |
| SOS-307 | Implement Stripe Connect |
| SOS-308 | View earnings (instructor) |
| SOS-309 | View payment details (student) |
| SOS-310 | Auto weekly payout |
| SOS-311 | View my payments (student) |

**Read the spec file directly** (`specifications/SOS-30X-*.md`) for any detailed planning conversation — do not paraphrase from this skill, since these are evolving.

**Key business decisions:**
- **Stripe Connect** is the core architecture: instructors are "connected accounts"; sOSSiety is the platform; commission is taken per transaction.
- **Per-transaction billing**, not subscription — the previous "instructor recurring subscription" idea was replaced by transactional payments on Roll Reviews and (eventually) class bookings.
- **Auto weekly payout** to instructors via Stripe Connect schedules.
- The `/settings` hub already reserves a "Subscription" placeholder — re-purpose this for "Payments & Earnings" once Stripe ships.

## 2. Class Slots Profile Header & Instructor Discovery (Specced)

| Spec | Topic |
|---|---|
| SOS-312 | Class slots profile header |
| SOS-313 | Find instructors redesign |

Both add discoverability surfaces. Read the spec files for current scope.

## 3. Instructor Agenda — Broken Intervals

**Status:** Open gap, not yet specced. Working hours is still a single start/end JSONB object — no support for split shifts (e.g., 08h–12h + 14h–18h). Estimated dev effort: ~1 day (Edu's old estimate).

When the client raises this again, write a spec under `specs/`.

## 4. Shared Class (Aula Compartilhada)

**Status: TBD — confirm with Pedro before scoping.** Originally planned as a Premium-only feature where students split a class cost with training partners. No code or migration exists in the repo. May have been deprioritized in favor of the Stripe transactional model. Verify intent before treating it as active.

### Original Concept (for reference if revived)

A student books a private class with an instructor and invites training partner(s) to split the cost. The instructor sets a % markup on the base price when shared; the total is divided equally among confirmed students.

**Pricing formula:**
```
total_class_price = class_value × (1 + shared_class_percentage / 100)
price_per_student = total_class_price ÷ number_of_confirmed_students
instructor_receives = total_class_price
```

**Key business rules previously agreed:**
- Partner must explicitly accept (no auto-confirmation)
- 48h deadline for partner response (vs. 7 days for instructor response)
- If deadline passes with only the organizer: auto-convert to solo
- If deadline passes with ≥2 students: proceed to instructor with confirmed students
- Location: academy only (no home visits — legal/safety decision)
- No belt/grade filter on partner list
- No mandatory "opt-in to be invited" toggle

**Proposed new statuses:** `pending_partners`, `pending_instructor`.

If revived, also map onto the new Stripe Connect model — splits become Stripe transfers per student, not a custom money-handling flow.

## 5. PWA Service Worker — Unified Push + Caching

**Status:** PWA is now active in `vite.config.ts` (`PWAWrapper` mounted in App). The previous "PWA disabled for OneSignal compatibility" issue was resolved with a unified service-worker design. Treat as **shipped**, but keep in mind for any future SW changes — they need to coexist with OneSignal.
