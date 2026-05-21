# LinkFin — Technical Capabilities for PMs

This reference is for Product Managers evaluating feasibility, scoping features, or discussing
technical constraints with engineering — no coding knowledge required.

---

## What the Platform Can Do Today

### Authentication
- Passwordless login (email OTP only — no passwords to manage or forget)
- Sessions expire automatically (access: 15 min, refresh: 7 days)
- Secure cookie-based auth for web app

### Notifications
- **Email** via SendGrid (transactional: OTP, confirmations)
- **SMS** via Twilio (phone OTP)
- Push notifications: not yet (PWA-ready infrastructure exists)

### File Storage
- Profile images stored on AWS S3
- Image upload + removal supported
- No document storage yet (KYC docs handled entirely by Didit externally)

### Verification Vendor (Didit)
- KYC (document ID check) + biometrics (face match)
- Didit handles the verification UX externally — user leaves the app briefly
- Webhook-based result delivery back to LinkFin
- Attempt limits enforced server-side (3 max per verification type)
- If vendor changes, only the Didit adapter needs replacing (interface-based design)

### Analytics
- PostHog installed on both frontend and backend
- Can track events, funnels, and user behavior
- Sentry for error monitoring (frontend + backend)

### Rate Limiting
- API-level rate limiting (prevents abuse)
- Waitlist endpoint: 5 requests/IP/60 seconds
- Backend uses `rate-limiter-flexible`

### Database
- PostgreSQL 18 (relational, ACID-compliant)
- All core data: users, sessions, vouches, scores, badges, social accounts
- Soft deletes throughout (data retained, not permanently removed by default)
- Redis for caching (reduces DB load on hot paths)

### API
- REST API with full Swagger/OpenAPI documentation
- Versioned (`/v1/...`) — breaking changes can be introduced cleanly

### PWA (Progressive Web App)
- Web app installable on mobile (add to home screen)
- Offline support infrastructure in place
- No separate iOS/Android native app currently

---

## Architectural Constraints & Implications

### Monorepo
- Backend + Frontend + UI library + shared types in one repo (`linkfin-platform`)
- Changes to shared types propagate to both frontend and backend
- Good for consistency; requires coordination on breaking changes

### Compliance (KYC/Biometrics)
- Fully delegated to **Didit** — LinkFin does not store document images
- KYC attempt limit (3) is a product decision baked in code — changeable
- KYC status is async (webhook) — UX must account for processing delay

### Social OAuth
- Tokens stored and refreshed server-side
- Metadata snapshots taken at link time — not continuously synced
- Platform policy changes (Meta, LinkedIn) could affect OAuth scopes/availability

### On-chain / NFT
- Email auth NFT minting is live (no gas fees for user currently)
- Other identity NFTs are "fake door" — UI exists, backend not implemented
- Blockchain integration is abstracted — future chain changes are possible

### Scalability Levers Available
- Redis caching layer exists
- Database connection pooling configured
- Queue system for async tasks (e.g., post-verification score updates)

---

## What's NOT Built Yet (Fake Door / Roadmap Signals)

The frontend has placeholder UI ("fake door") for features the team wants to gauge interest on:
- NFT minting for KYC, biometrics, social proof (beyond email)
- Additional vouch types or vouch reactions
- Advanced scoring configurations

These represent validated design direction, not confirmed roadmap items.

---

## Integration Map

```
User
 │
 ├─ Web App (Next.js PWA)
 │    └─ API calls → Backend (NestJS)
 │                      │
 │                      ├─ PostgreSQL (primary data)
 │                      ├─ Redis (cache)
 │                      ├─ AWS S3 (images)
 │                      ├─ SendGrid (email)
 │                      ├─ Twilio (SMS)
 │                      ├─ Didit (KYC/biometrics)
 │                      ├─ Google Maps (address)
 │                      ├─ Facebook OAuth
 │                      ├─ LinkedIn OAuth
 │                      ├─ Instagram OAuth
 │                      ├─ PostHog (analytics)
 │                      └─ Sentry (errors)
 │
 └─ Landing Page (React/Vite)
      └─ Supabase Edge Function → Waitlist DB
```

---

## Key Technical Decisions with PM Relevance

| Decision | Implication for PM |
|---|---|
| Passwordless (OTP only) | Reduces onboarding friction; no "forgot password" support needed |
| Soft deletes everywhere | User data can be recovered; compliance/audit friendly |
| Attempt limits on KYC (3 max) | Users who fail 3x are permanently blocked from KYC — UX and support process needed |
| Social metadata snapshot (not live sync) | Social account stats shown are point-in-time, not real-time |
| Fake door NFT UI | Engineering cost is low to ship these; prioritize based on waitlist interest signals |
| Monorepo | New features affecting both frontend and backend ship together |
| Supabase for waitlist (separate from main platform) | Waitlist data is in a different system — migration/import needed at launch |
