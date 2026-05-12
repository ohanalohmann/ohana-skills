---
name: linkfin
description: >
  Provides complete product and project context for LinkFin — a decentralized digital identity
  and trust verification platform. Use this skill when the user invokes /linkfin or asks to
  work in the context of the LinkFin product. Loads essential PM-level context: product vision,
  positioning, core features, current status, target audience, tech capabilities, and project
  structure — without requiring codebase review.
---
<!-- version: 2026-05-12 -->

# LinkFin — Product Context for PMs

## Product in One Line

LinkFin is a **decentralized digital identity and trust platform** that lets users build a portable, verifiable reputation that works across all online platforms — eliminating the need to rebuild trust from scratch every time they join a new community or service.

## Current Status

**Pre-launch / Waitlist phase.** The landing page (`linkfin-landing-page`) is live and collecting waitlist emails. The full platform (`linkfin-platform`) is in active development. No public pricing has been announced.

## The Problem Being Solved

Four compounding pain points in digital trust today:

| Problem | What it means |
|---|---|
| **The Bot Problem** | Rise of AI makes it hard to distinguish real humans from automated accounts |
| **High Risk** | Sophisticated scams make it difficult for employers, lenders, buyers, and communities to verify identity |
| **Isolated Information** | Online reputation is trapped per-platform — users restart from zero on every new community |
| **Centralized Control** | Platforms own user data and reputation; users lose everything if banned or if the platform closes |

## Value Proposition

> *"Stop rebuilding trust on every platform. LinkFin creates a trusted profile that works everywhere by connecting your existing social status with tamper-proof verification."*

- Portable, instantly-trusted reputation
- User-controlled identity (not owned by any single platform)
- Backed by real verification (KYC, biometrics, social proof)
- Reduces friction in every interaction that requires trust

## Target Audiences

1. **Online Sellers** — Need credibility to sell products
2. **Freelancers** — Need portable skills/work history proof
3. **Professionals** — Need verified credentials across platforms
4. **Community Members** — Need to prove authenticity
5. **Job Seekers** — Need verifiable work history

## Core Feature Areas

### 1. Identity Verification
- **Email verification** (OTP-based, included in base onboarding)
- **Phone verification** (OTP via Twilio)
- **KYC** (government ID check via Didit, max 3 attempts)
- **Biometrics** (facial recognition via Didit, max 3 attempts)
- **Address verification** (Google Maps API)

### 2. Social Proof Integration
- OAuth linking for **LinkedIn**, **Facebook**, **Instagram**
- Account metadata snapshot at connection time
- Supports personal and business account types

### 3. Trust Score & Badge System
A progressive trust score based on 7 categories:
- Core Identity (KYC)
- Basic Info (profile completeness)
- High Security (biometrics + phone)
- Social Proof (social accounts linked)
- Trust Received (vouches from others)
- Network Engagement (interactions)
- Profile Visits

**5-level badge progression:** Verified → Reliable → Established → Trusted → Certified
Badge unlock requires minimum points + minimum account age.

### 4. Vouch System (Peer Endorsements)
Users can vouch for each other using typed reactions:
- Positive: HEART, SMILE, THUMBS_UP
- Negative: THUMBS_DOWN, CONFUSED
- Moderation: BOT (flags suspected bots)
- Vouches can include comments and replies
- Report system for inappropriate vouches (harassment, hate speech, fake, etc.)

### 5. Identity Wallet & NFT Minting
- Identity data (email auth initially) minted as on-chain NFTs
- Future minting for additional verification layers
- "Fake door" UI patterns in place for upcoming features

### 6. Public Profile
- Shareable profile with trust score, badges, vouch history
- Privacy controls (location can be hidden even if verified)
- Profile visits tracked as score activity

## Go-to-Market Approach

- **Waitlist-first**: Building demand before full launch
- **"Access is limited"** framing to generate urgency
- Landing page hero CTA: email capture → Supabase waitlist
- No pricing visible yet; future paid tiers implied

## Project Repositories

| Repo | Purpose | Stack |
|---|---|---|
| `linkfin-landing-page` | Marketing + waitlist capture | React, Vite, Supabase, Tailwind |
| `linkfin-platform` | Full product (monorepo) | NestJS + Next.js 16 PWA, PostgreSQL, Redis |

### Platform Monorepo Structure
```
linkfin-platform/
├── apps/backend/     NestJS API (REST + Swagger)
├── apps/web-app/     Next.js 16 PWA (React 19)
├── packages/shared/  Types, DTOs, validation schemas
└── packages/ui/      Atomic design component library
```

## Key Third-Party Integrations

| Integration | Purpose |
|---|---|
| **Didit** | KYC + biometric verification |
| **SendGrid** | Transactional email |
| **Twilio** | SMS/phone OTP |
| **AWS S3** | Profile image storage |
| **Google Maps API** | Address search/validation |
| **PostHog** | Product analytics |
| **Sentry** | Error tracking |
| Facebook/LinkedIn/Instagram | OAuth social linking |

## Brand

- **Colors:** Primary Blue `#004DFF`, Accent Yellow `#FFE74A`, Light Grey `#F5F8FC`
- **Typography:** Plus Jakarta Sans (sans), Instrument Serif (serif), Inter
- **Tone:** Empowering, trustworthy, forward-thinking

---

## Reference Files

For deeper dives, read the following as needed:

- **[features.md](references/features.md)** — Detailed breakdown of every feature, user flows, and edge cases (useful for writing specs, FAQs, or evaluating new feature requests)
- **[tech-capabilities.md](references/tech-capabilities.md)** — Technical constraints and capabilities in PM terms (useful for feasibility discussions, vendor evaluation, or scoping)
- **[positioning.md](references/positioning.md)** — Competitive context, market framing, and messaging details (useful for market analysis, investor decks, or GTM strategy)
