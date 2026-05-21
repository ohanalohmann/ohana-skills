# LinkFin — Detailed Feature Reference

## Authentication & Onboarding

**Flow:** Email-first, passwordless
1. User enters email → receives OTP
2. OTP verified → JWT issued (access token 15min, refresh 7 days)
3. Profile setup begins (username, name, photo)
4. Progressive verification steps unlocked

**Session management:**
- HTTP-only cookies for web (security best practice)
- Refresh token rotation on each use
- Sign-out invalidates session server-side

---

## Identity Verification Details

### Email Verification
- Completed during onboarding (OTP-based)
- Awards points toward Core Identity score category

### Phone Verification
- SMS OTP via Twilio
- User inputs number → receives code → enters code
- Awards points toward High Security score category

### KYC (Know Your Customer)
- Powered by **Didit** compliance vendor
- User redirected to Didit session URL
- Documents checked: government ID
- **Max 3 attempts** per user
- Status lifecycle: PENDING → COMPLETED / EXPIRED / FAILED
- Webhook callback from Didit updates status in real-time
- Awards points toward Core Identity (highest value)

### Biometrics
- Powered by **Didit** (facial recognition)
- **Max 3 attempts** per user
- Same status lifecycle as KYC
- Frontend polls session status after initiation
- Awards points toward High Security score category

### Address Verification
- Google Maps API for address search/autocomplete
- User selects address from suggestions
- `hideLocation` flag: verified but hidden from public profile
- Awards points toward Basic Info category

---

## Trust Score System

### Score Categories

| Category | What earns points | Notes |
|---|---|---|
| Core Identity | KYC, email verification | Highest weight |
| Basic Info | Username, photo, address | Profile completeness |
| High Security | Biometrics, phone verification | |
| Social Proof | LinkedIn, Facebook, Instagram linked | Per platform |
| Trust Received | Vouches received (positive types) | |
| Network Engagement | Vouches sent, interactions | |
| Profile Visits | Others viewing your profile | |

Each category has a **max points cap per user** to prevent gaming.

### Badge System

| Level | Badge Name | Requirements |
|---|---|---|
| 1 | Verified | Min points threshold + min account age |
| 2 | Reliable | Higher points + older account |
| 3 | Established | ... |
| 4 | Trusted | ... |
| 5 | Certified | Highest points + longest account age |

- Badges earned are stored with `earnedAt` timestamp
- Badge requirements defined in `BadgeRequirement` entities
- Score breakdown endpoint available: shows points per category + badges earned

---

## Vouch System

### Creating a Vouch
- Any user can vouch for any other user's public profile
- Must select a vouch type
- Optional free-text comment

### Vouch Types

| Type | Sentiment | Score-eligible | Replyable |
|---|---|---|---|
| HEART | Positive | Yes | Yes |
| SMILE | Positive | Yes | Yes |
| THUMBS_UP | Positive | Yes | Yes |
| THUMBS_DOWN | Negative | No | Yes |
| CONFUSED | Neutral/negative | No | Yes |
| BOT | Moderation flag | No | No |

### Vouch Replies
- One reply allowed per vouch (counter-response)
- Reply creates a parent-child relationship
- Not all vouch types support replies (BOT does not)

### Reporting Vouches
Reason categories:
- `harassment`
- `hate_speech`
- `sexual_content`
- `conflict_of_interest`
- `fake_or_dishonest`
- `other`

Report status: PENDING → APPROVED / REJECTED
Admin reviews reports and approves/rejects in admin panel.

### Soft Delete
- Vouches are soft-deleted (retain record with `deletedAt` timestamp)
- Users can remove their own vouches

---

## Social Media Integration

### Supported Platforms
- **LinkedIn** (personal + business)
- **Facebook** (personal + business)
- **Instagram** (personal + business)

### Integration Flow
1. User initiates OAuth flow from profile
2. Platform redirects to social OAuth consent screen
3. Callback received, tokens stored
4. Account metadata snapshot saved (follower counts, profile info at time of linking)
5. Account status set to VERIFIED

### Account States
- `ACTIVE` — Linked and working
- `DISABLED` — Temporarily inactive
- `REVOKED` — User removed access
- `BANNED` — Admin action
- `UNLINKED` — User disconnected

### Verification Methods (future-ready)
- `oauth` (current)
- `signature`
- `extension`
- `manual`

---

## Profile System

### Public Profile (unauthenticated access)
- Name, username, profile image
- Trust score + current badge
- Vouch history (received vouches)
- Social accounts linked (visible)

### Private Profile (authenticated)
- All public fields +
- Email, phone
- Full address (if `hideLocation` = false)
- Score breakdown by category
- KYC/biometrics status

### Profile Deletion
- Soft delete with reason tracking
- Reason categories captured for analytics
- User data retained for compliance

---

## NFT Identity Wallet

### Current State
- Email authentication NFT minting implemented (no payment required in current release)
- Minting available for email-verified identity

### Roadmap (Fake Door UI present)
- Minting for KYC verification
- Minting for biometrics
- Minting for social proof
- These UI elements exist but are not yet functional ("fake door" pattern to gauge interest)

---

## Admin Features

- List all vouch reports
- View reported vouches with context
- Approve or reject reports
- Protected by `ADMIN_API_KEY`
