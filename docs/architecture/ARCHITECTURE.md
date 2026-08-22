# Personal Brand Portfolio Platform — Architecture Document

| Field | Value |
|-------|-------|
| **Project Name** | Personal Brand Portfolio Platform |
| **Document Title** | System Architecture & Implementation Plan |
| **Version** | 1.0.0 |
| **Date** | 2026-08-22 |
| **Status** | AWAITING APPROVAL |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Reference Website Analysis](#2-reference-website-analysis)
3. [Product Vision](#3-product-vision)
4. [Information Architecture](#4-information-architecture)
5. [Feature Inventory](#5-feature-inventory)
6. [User Roles](#6-user-roles)
7. [CMS Architecture](#7-cms-architecture)
8. [Content Model](#8-content-model)
9. [Placeholder Data Strategy](#9-placeholder-data-strategy)
10. [Admin Panel Architecture](#10-admin-panel-architecture)
11. [Public Website Architecture](#11-public-website-architecture)
12. [Flutter Architecture](#12-flutter-architecture)
13. [Backend Architecture](#13-backend-architecture)
14. [Database Design](#14-database-design)
15. [API Design](#15-api-design)
16. [Authentication & RBAC](#16-authentication--rbac)
17. [Media Architecture](#17-media-architecture)
18. [SEO Architecture](#18-seo-architecture)
19. [Internationalization](#19-internationalization)
20. [Security](#20-security)
21. [Testing Strategy](#21-testing-strategy)
22. [CI/CD](#22-cicd)
23. [Deployment Architecture](#23-deployment-architecture)
24. [Cost Analysis](#24-cost-analysis)
25. [Deferred Paid Services Register](#25-deferred-paid-services-register)
26. [Scaling Strategy](#26-scaling-strategy)
27. [Risks](#27-risks)
28. [Architecture Decision Records](#28-architecture-decision-records)
29. [Architecture Self-Critique](#29-architecture-self-critique)
30. [Deployment-Readiness Criteria](#30-deployment-readiness-criteria)
31. [Final Recommendation](#31-final-recommendation)
32. [Approval Section](#32-approval-section)

---

## 1. Executive Summary

This document defines the architecture for a **dynamic personal professional portfolio platform** with a full admin CMS. The system separates **content from code**: all personal identity, copy, media references, section configuration, and SEO metadata are stored in a database and managed through an admin panel.

**Primary stack (recommended):**

| Layer | Technology |
|-------|------------|
| Public + Admin UI | Flutter Web (dual entry points) |
| State management | Riverpod |
| Backend API | FastAPI (Python) |
| Database | PostgreSQL (Docker locally) |
| API style | REST + OpenAPI |
| Auth | JWT (access + refresh), bcrypt |
| Media | Local filesystem (abstracted) |
| Monorepo | Single repository |

**Current phase:** $0 paid services — local development, Docker PostgreSQL, local media, mock email.

**NOT in scope until approved:** production deployment, paid hosting, paid storage, paid email/SMS, AI features, full appointment booking.

---

## 2. Reference Website Analysis

**Reference:** https://drsushmitaroy.com/ (redirects/canonical to sushmitaeyecare.com)

> The reference is inspiration only — not a clone target.

### 2.1 What Works (Retain Conceptually)

| Element | Reference Behavior | Our Improvement |
|---------|-------------------|-----------------|
| Sticky navigation | Logo + Home/About/Services/Videos/Contact + phone CTA | CMS-driven nav labels, configurable primary CTA |
| Hero | Name, specialty, stats (3+/3000+/7+), portrait, consultation CTA | Dynamic stats, badges, hero image from CMS |
| Early conversion block | Phone, email, social, chamber hours, map | Generic "Contact & Location" module |
| About | Bio, credentials snippet, schedule card, photo | Short + long bio, affiliations, availability |
| Services | Image cards with title + description (7 services) | Reorderable service cards with icons/images |
| Videos | Facebook reel embeds | YouTube/Vimeo/Facebook embed URLs from CMS |
| Qualifications | MBBS, BCS, D.O. cards | Generic qualification/education cards |
| Testimonials | Carousel with stars, quote, name, category | Configurable client testimonials |
| Bottom CTA | Trust badges + call button | Configurable CTA block |
| Footer | Contact, service links, schedule, social | Fully CMS-managed footer columns |
| SEO | Meta tags, OG, Twitter, JSON-LD Physician schema | Generic Person/ProfessionalService schema from CMS |

### 2.2 What to Improve

- **Visual identity:** Reference uses Bootstrap template patterns; we target premium typography (Cormorant Garamond + DM Sans), refined spacing, subtle motion, no template feel.
- **Hard-coded content:** Reference embeds all text in HTML; we move 100% to CMS.
- **Medical lock-in:** Reference uses ophthalmology terminology throughout; we use profession-agnostic labels ("Professional Services", "Clients Served").
- **Section rigidity:** Reference order is fixed in HTML; we use configurable section registry.
- **SEO on SPA:** Reference is server-rendered HTML; Flutter Web needs hybrid meta injection (see §18).
- **Admin:** Reference has no CMS; we build full admin.
- **Accessibility:** Reference has partial ARIA; we enforce contrast, focus, keyboard nav, reduced motion.

### 2.3 Reference Visual Notes (Not Copied)

- Color palette: deep blue (#0B2F69) + teal accent — we use a distinct premium palette (warm ivory background, deep navy primary, gold accent).
- Fonts: Montserrat + Cormorant Garamond — we use **DM Sans + Fraunces** for differentiation.
- Animations: WOW.js scroll reveals — we use subtle Flutter implicit animations.

---

## 3. Product Vision

Build a **reusable professional portfolio platform** capable of representing doctors, lawyers, engineers, consultants, academics, executives, and other personal brands — without code changes when switching professions.

**Core principle:** CONTENT MUST BE SEPARATED FROM CODE.

**MVP goals:**
- Public Flutter Web portfolio driven by API
- Secure admin CMS for all content
- Draft → Preview → Publish workflow
- Local/dev infrastructure at $0 cost
- Production-ready code, not deployed

---

## 4. Information Architecture

### 4.1 Recommended Section Structure

Sections are **configuration-driven** (enable/disable, reorder, rename). Default order:

| Order | Section Key | Purpose |
|-------|-------------|---------|
| 1 | `hero` | Identity, headline, stats, primary CTA |
| 2 | `contact_strip` | Quick contact + location preview (optional, high conversion) |
| 3 | `about` | Biography, photo, affiliations |
| 4 | `statistics` | Key metrics bar |
| 5 | `services` | Professional services/expertise |
| 6 | `experience` | Career timeline |
| 7 | `qualifications` | Degrees, certifications |
| 8 | `organizations` | Affiliations, institutions |
| 9 | `media_videos` | Embedded video gallery |
| 10 | `testimonials` | Social proof carousel |
| 11 | `gallery` | Photo gallery (optional) |
| 12 | `locations` | Offices/chambers + map + hours |
| 13 | `cta_banner` | Conversion block |
| 14 | `contact_form` | Inquiry form (optional) |

**Excluded from MVP (documented as future modules):**
- Full appointment/booking system
- Blog/articles
- AI content generation
- Multilingual UI (schema-ready only)

### 4.2 Structured CMS vs Page Builder

**Decision: Structured CMS** (not a drag-and-drop page builder).

| Approach | Verdict |
|----------|---------|
| Full page builder | Rejected — over-engineered for single-page portfolio |
| Structured sections + typed content | **Selected** — predictable UX, easier validation, faster MVP |
| Hard-coded sections | Rejected — violates core principle |

Admins configure **which sections appear and in what order**. Each section type has a dedicated admin editor with typed fields — no raw JSON editing required.

---

## 5. Feature Inventory

### 5.1 Public Website (MVP)

- [ ] Dynamic single-page portfolio (scroll sections)
- [ ] Responsive layouts (mobile → large desktop)
- [ ] CMS-driven navigation and footer
- [ ] Loading / error / empty / retry states
- [ ] Contact form with validation
- [ ] External video embeds (YouTube, Vimeo, Facebook)
- [ ] Google Maps embed via URL
- [ ] Social link bar
- [ ] Optional CV download (PDF upload)
- [ ] Offline-tolerant read cache (stale-while-revalidate)

### 5.2 Admin CMS (MVP)

- [ ] Dashboard with content completeness
- [ ] Profile & site settings editor
- [ ] Section manager (enable, reorder, rename)
- [ ] CRUD for all content types
- [ ] Media library (upload, alt text, delete)
- [ ] SEO metadata editor
- [ ] Theme settings (colors, fonts from presets)
- [ ] Draft / preview / publish
- [ ] Contact inquiry inbox
- [ ] Audit log (admin actions)

### 5.3 Backend (MVP)

- [ ] REST API with OpenAPI docs
- [ ] JWT authentication
- [ ] RBAC (Super Admin, Admin, Editor)
- [ ] Rate limiting & brute-force protection
- [ ] Local media storage
- [ ] Mock email adapter for contact notifications
- [ ] Seed/reset demo data command

---

## 6. User Roles

| Role | Permissions |
|------|-------------|
| **SUPER_ADMIN** | All content + user management + system settings |
| **ADMIN** | All content + site settings (no user deletion) |
| **EDITOR** | Content CRUD + media upload (no users, no destructive settings) |

MVP implements all three with simple role enum on `admin_users.role`.

---

## 7. CMS Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Flutter Admin App                        │
│  Dashboard │ Editors │ Media │ SEO │ Preview │ Publish      │
└──────────────────────────┬──────────────────────────────────┘
                           │ REST API (JWT)
┌──────────────────────────▼──────────────────────────────────┐
│                    FastAPI Backend                           │
│  Auth │ Content Services │ Media │ Publish │ Contact        │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│              PostgreSQL + Local File Storage                 │
└─────────────────────────────────────────────────────────────┘
```

**Publish workflow:**
1. Editor saves content as `draft`
2. Preview via `?preview_token=<signed>` or admin in-app preview (calls draft API)
3. Publish sets `status=published`, updates `published_at`
4. Public API returns only `published` records
5. Optional: store last published snapshot in `content_revisions` for restore

---

## 8. Content Model

### 8.1 Entity Overview

| Entity | Cardinality | Notes |
|--------|-------------|-------|
| `site_settings` | 1 | Site name, logo, favicon, default locale |
| `profile` | 1 | Name, titles, bios, profile photo ref |
| `theme_settings` | 1 | Color tokens, font presets |
| `sections` | N | type, order, visible, title, subtitle, status |
| `statistics` | N | label, value, icon, order |
| `services` | N | title, subtitle, description, image, order |
| `qualifications` | N | title, institution, year, description |
| `education` | N | degree, institution, period |
| `experience` | N | role, org, period, description |
| `organizations` | N | name, logo, role, url |
| `testimonials` | N | quote, author, role, rating, photo |
| `media_assets` | N | file metadata (path, mime, alt, size) |
| `videos` | N | platform, embed_url, title, thumbnail |
| `gallery_items` | N | image ref, caption, order |
| `social_links` | N | platform, url, enabled, order |
| `locations` | N | name, address, map_url, hours JSON |
| `contact_settings` | 1 | phone, email, whatsapp, form config |
| `cta_settings` | 1 | headline, description, button configs |
| `navigation_items` | N | label, target, order, visible |
| `footer_settings` | 1 | columns JSON, copyright template |
| `seo_settings` | 1 | title, description, OG, canonical, schema type |
| `contact_inquiries` | N | form submissions |
| `content_revisions` | N | entity ref, snapshot JSON, created_by |
| `audit_logs` | N | action, user, entity, timestamp |
| `admin_users` | N | email, password_hash, role |

### 8.2 Section Types Enum

`hero`, `about`, `statistics`, `services`, `experience`, `qualifications`, `organizations`, `media_videos`, `testimonials`, `gallery`, `locations`, `contact_strip`, `cta_banner`, `contact_form`

### 8.3 i18n Schema (Future-Ready)

Translatable fields use JSONB column pattern: `title_i18n: {"en": "...", "bn": "..."}` with fallback to `en`. No translation UI in MVP.

---

## 9. Placeholder Data Strategy

- Seed script loads **DEMO / PLACEHOLDER CONTENT** clearly labeled
- Example identity: "Dr. Example Name" / "Senior Specialist & Consultant"
- Admin dashboard shows banner: "Demo content active — replace before launch"
- `python -m app.cli reseed` and `python -m app.cli clear_demo` commands
- All placeholder values live in DB seed, **never in Flutter source**

---

## 10. Admin Panel Architecture

**Decision: Single monorepo, dual Flutter entry points.**

| Entry | Path | Purpose |
|-------|------|---------|
| Public | `apps/portfolio/lib/main_public.dart` | Minimal bundle, no admin routes |
| Admin | `apps/portfolio/lib/main_admin.dart` | Full CMS, auth gate |

**Rationale:** Smaller public bundle vs single app with admin routes; shared packages for models/API/theme; one CI pipeline.

**Admin UX highlights:**
- Sidebar navigation by content area
- Unsaved changes warning
- Delete confirmation dialogs
- Profile completeness widget on dashboard
- In-app preview opens public site with preview token

---

## 11. Public Website Architecture

- Single scroll page composed of `SectionRenderer` widgets keyed by section type
- `SectionListProvider` fetches ordered published sections from API
- Each section widget fetches its typed content (or bundled in single `/api/public/page` endpoint for performance)
- Design system in `packages/ui_kit/`
- Breakpoints: 360, 600, 900, 1200, 1600 px

**API caching:** Client-side cache with 5-minute TTL; show stale content on network failure with retry banner.

---

## 12. Flutter Architecture

```
portfolio-platform/
├── apps/
│   └── portfolio/          # Flutter app (public + admin entry points)
├── packages/
│   ├── api_client/         # Typed REST client, DTOs
│   ├── models/             # Shared domain models
│   └── ui_kit/             # Design system components
├── backend/                # FastAPI application
├── docs/
├── docker/
└── .github/workflows/
```

**State management: Riverpod** — compile-safe, testable, good async support.

**Feature modules:**
```
lib/
├── core/           # config, routing, theme, constants
├── shared/         # widgets, utils, extensions
├── features/
│   ├── public/     # section widgets, home page
│   ├── admin/      # dashboard, editors, media
│   └── auth/       # login, session
```

---

## 13. Backend Architecture

**FastAPI modular monolith:**

```
backend/app/
├── main.py
├── core/           # config, security, deps
├── models/         # SQLAlchemy models
├── schemas/        # Pydantic DTOs
├── api/
│   ├── public/     # unauthenticated read endpoints
│   └── admin/      # authenticated CRUD
├── services/       # business logic
├── repositories/   # data access
└── cli/            # seed, reseed commands
```

**Why FastAPI over NestJS/Django:**
- Automatic OpenAPI → easy Flutter client generation
- Async performance for I/O-bound CMS workloads
- Pydantic validation aligns with strong DTO requirement
- Lighter than Django for API-only backend
- Python ecosystem for future data/ML modules (deferred)

---

## 14. Database Design

**PostgreSQL 16** via Docker Compose locally.

Key indexes:
- `sections(site_id, sort_order)` 
- `services(status, sort_order)`
- All list entities: `(status, sort_order)`
- `admin_users(email)` UNIQUE
- `audit_logs(created_at DESC)`

**Migrations:** Alembic.

**Local dev alternative:** SQLite supported via env flag for zero-Docker quick start; PostgreSQL is canonical.

---

## 15. API Design

**REST** with consistent envelope:

```json
{
  "data": { ... },
  "meta": { "page": 1, "total": 10 }
}
```

Error envelope:
```json
{
  "error": { "code": "VALIDATION_ERROR", "message": "...", "details": [] }
}
```

### Key Endpoints

| Method | Path | Auth | Purpose |
|--------|------|------|---------|
| GET | `/api/public/page` | No | Full published page payload |
| GET | `/api/public/page?preview_token=` | Token | Draft preview |
| GET | `/api/public/sitemap.xml` | No | Sitemap |
| GET | `/api/public/robots.txt` | No | Robots |
| GET | `/api/public/meta` | No | SEO meta for SSR injection |
| POST | `/api/public/contact` | No | Contact form (rate limited) |
| POST | `/api/admin/auth/login` | No | Login |
| POST | `/api/admin/auth/refresh` | Refresh | Token refresh |
| CRUD | `/api/admin/{resource}` | JWT | Admin content management |
| POST | `/api/admin/media/upload` | JWT | File upload |
| POST | `/api/admin/publish` | JWT | Publish all drafts |
| GET | `/health` | No | Health check |

Full OpenAPI spec generated at `/docs`.

---

## 16. Authentication & RBAC

- Passwords: **bcrypt** (cost factor 12)
- Tokens: JWT access (15 min) + refresh (7 days, rotated)
- Refresh tokens stored hashed in DB, revocable
- Login rate limit: 5 attempts / 15 min / IP
- Account lockout after 10 failed attempts
- Password reset: token-based, mock email in dev
- CORS: configured per environment
- CSRF: not required for JWT bearer API; use SameSite cookies if cookie auth added later

---

## 17. Media Architecture

```
MediaStorage (interface)
├── LocalMediaStorage (MVP) → ./storage/media/
└── S3MediaStorage (FUTURE)
```

- Max upload: 10 MB images, 50 MB PDF (CV)
- Allowed MIME: image/jpeg, image/png, image/webp, application/pdf
- Store: UUID filename, original name in metadata
- Serve via `/media/{id}` with cache headers
- Database stores: id, path, mime, size, alt_text, width, height

---

## 18. SEO Architecture

### 18.1 Flutter Web SEO Challenge

Flutter Web renders client-side; crawlers may not execute JS fully. **Hybrid lite approach (MVP, no second frontend):**

1. **FastAPI meta endpoint** (`/api/public/meta`) returns title, description, OG tags, JSON-LD
2. **nginx/FastAPI proxy** injects meta into `index.html` template on each request (server-side string replace)
3. **Static files:** `robots.txt`, `sitemap.xml` served by backend from CMS data
4. **Semantic HTML** in Flutter web renderer (headings, alt text from CMS)
5. **Structured data:** JSON-LD `Person` or `ProfessionalService` (configurable in SEO settings)

### 18.2 Future Enhancement (Deferred)

- Prerender service (Prerender.io or self-hosted headless Chrome) for full HTML snapshots
- Separate SSR landing page — only if SEO metrics require it post-launch

**Approval note:** This hybrid approach avoids introducing React/Next.js while addressing critical meta tags. Full prerender can be added later without architecture rewrite.

---

## 19. Internationalization

- Schema: JSONB i18n fields on translatable entities
- MVP UI: English only
- Future: admin locale tabs, public locale switcher
- Bangla (bn) supported in schema from day one

---

## 20. Security

| Control | Implementation |
|---------|----------------|
| Password hashing | bcrypt |
| Auth | JWT + refresh rotation |
| RBAC | Role enum middleware |
| Input validation | Pydantic + Flutter form validators |
| SQL injection | SQLAlchemy parameterized queries |
| XSS | Output encoding, CSP headers |
| Rate limiting | slowapi |
| File uploads | MIME sniff + size limits + UUID names |
| Secrets | Environment variables, never in Flutter |
| Audit | Admin action logging |
| Headers | HSTS, X-Content-Type-Options, X-Frame-Options |
| Dependencies | pip-audit, dart pub audit in CI |

---

## 21. Testing Strategy

### Flutter
- Unit tests: providers, validators, DTO parsing
- Widget tests: section components, forms, responsive breakpoints
- Integration tests: public page load, admin login flow

### Backend
- pytest: unit tests for services
- API tests: httpx TestClient for all endpoints
- Auth tests: login, RBAC denial, token refresh
- Publish workflow test: draft invisible → publish visible

### E2E (Critical Flow)
1. Admin logs in
2. Edits profile + hero
3. Adds service
4. Previews draft
5. Publishes
6. Public API returns updated content

---

## 22. CI/CD

**GitHub Actions (free tier):**

```
PR → lint (dart analyze, ruff) → test (flutter test, pytest) → build (flutter build web) → artifact upload
```

- Manual deployment gate (no auto-deploy)
- Security: pip-audit, OSV scanner
- No paid CI services

---

## 23. Deployment Architecture

**Documented but NOT activated:**

| Component | Future Target |
|-----------|---------------|
| Frontend | Static hosting (Cloudflare Pages / Firebase Hosting) |
| Backend | Railway / Render / Fly.io |
| Database | Managed PostgreSQL |
| Media | S3 / Cloudflare R2 |
| CDN | Cloudflare |

Docker Compose provided for local full-stack.

---

## 24. Cost Analysis

### Current Phase: $0

| Item | Cost |
|------|------|
| Local dev | $0 |
| Docker PostgreSQL | $0 |
| GitHub Actions (public repo) | $0 |
| Local media storage | $0 |
| Mock email | $0 |

### Future Production Estimates (Assumptions)

| Scale | Est. Monthly |
|-------|-------------|
| 100 visitors | $5–15 |
| 1,000 visitors | $15–40 |
| 10,000 visitors | $40–120 |
| 100,000 visitors | $150–500 |

Breakdown: hosting ($5–20), DB ($7–25), storage/CDN ($5–50), domain ($1/mo amortized).

*Exact costs depend on provider pricing at deployment time.*

---

## 25. Deferred Paid Services Register

| Service | Purpose | Current Alternative | Why Needed Later | Trigger | Est. Cost | Approval |
|---------|---------|---------------------|------------------|---------|-----------|----------|
| Cloudflare R2 / S3 | Media storage | Local filesystem | Scale, CDN | >1GB media or multi-instance | $5+/mo | Required |
| SendGrid / Resend | Contact email | Mock adapter | Real notifications | Production launch | $0–20/mo | Required |
| Managed PostgreSQL | Database | Docker local | Reliability | Production launch | $7+/mo | Required |
| Domain registrar | Public URL | localhost | Go-live | Owner decision | ~$12/yr | Required |
| Prerender.io | SEO snapshots | Meta injection | Search ranking | Post-launch SEO audit | $0–50/mo | Optional |
| Google Analytics | Traffic | None/local log | Marketing insight | Owner decision | $0 | Optional |
| Sentry | Error monitoring | Logs | Production debugging | Production launch | $0–26/mo | Optional |

**No deferred service may be activated without explicit approval.**

---

## 26. Scaling Strategy

1. **Phase 1 (MVP):** Single server, local/ small VPS, PostgreSQL, local/S3 media
2. **Phase 2:** CDN for static assets + media, connection pooling (PgBouncer)
3. **Phase 3:** Read replicas if needed, horizontal API instances behind load balancer
4. **Phase 4:** Extract media service if storage IO becomes bottleneck

Modular monolith allows extraction without rewrite.

---

## 27. Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| Flutter Web SEO limitations | Medium | Hybrid meta injection + future prerender |
| Large admin bundle | Low | Separate admin entry point |
| Content model churn | Medium | Migrations + revision snapshots |
| Scope creep (booking, blog, AI) | High | Strict MVP boundary, deferred register |
| Non-technical admin confusion | Medium | Typed editors, completeness dashboard |
| Media storage on single disk | Medium | Storage abstraction, future S3 |

---

## 28. Architecture Decision Records

### ADR-001: Flutter as Primary Frontend
**Status:** Accepted  
**Context:** Requirement mandates Flutter for Web/iOS/Android path.  
**Decision:** Flutter Web for public + admin with dual entry points.  
**Consequences:** SEO requires hybrid approach; excellent cross-platform future.

### ADR-002: FastAPI Backend
**Status:** Accepted  
**Context:** Need async CRUD API with OpenAPI.  
**Decision:** FastAPI + SQLAlchemy + Alembic.  
**Consequences:** Python ecosystem; team needs Python familiarity.

### ADR-003: PostgreSQL
**Status:** Accepted  
**Context:** Relational CMS data with ordering, relations, publishing state.  
**Decision:** PostgreSQL primary; SQLite optional for quick dev.

### ADR-004: REST over GraphQL
**Status:** Accepted  
**Context:** CRUD-heavy CMS with predictable endpoints.  
**Decision:** REST + OpenAPI.  
**Consequences:** Simpler caching; multiple requests for complex pages (mitigated by aggregated `/public/page`).

### ADR-005: Riverpod State Management
**Status:** Accepted  
**Context:** Need testable, compile-safe state for Flutter.  
**Decision:** flutter_riverpod.  
**Consequences:** Learning curve if team knows Bloc only.

### ADR-006: Structured CMS over Page Builder
**Status:** Accepted  
**Context:** Single-page portfolio with typed sections.  
**Decision:** Section registry with typed editors.  
**Consequences:** Less flexibility than page builder; faster MVP and better validation.

### ADR-007: Monorepo
**Status:** Accepted  
**Context:** Flutter + backend + shared models.  
**Decision:** Single repo with apps/packages/backend.  
**Consequences:** Simpler CI; larger repo.

### ADR-008: Hybrid SEO (Meta Injection)
**Status:** Accepted  
**Context:** Flutter Web SEO limitations.  
**Decision:** Server-injected meta + JSON-LD; no second frontend in MVP.  
**Consequences:** May need prerender later for full HTML indexing.

---

## 29. Architecture Self-Critique

| Question | Assessment |
|----------|------------|
| Too complicated? | No — structured CMS is simpler than page builder + microservices |
| CMS over-engineered? | No — typed entities match domain; section registry adds flexibility without page builder |
| Flutter Web for public site? | Yes, with hybrid SEO — acceptable for MVP; monitor post-launch |
| Database maintainable? | Yes — normalized entities, clear relationships |
| Admin usable by non-technical owner? | Yes — dedicated editors per section, no JSON editing |
| Profession change without rewrite? | Yes — generic labels, configurable terminology |
| Zero paid services in dev? | Yes — Docker + local storage + mock email |
| Drafts isolated from public? | Yes — status field + preview token |
| Similar to reference site? | No — distinct visual identity and generic professional model |
| Unnecessary dependencies? | Minimal — standard Flutter + FastAPI stack |

**Revisions made after critique:**
- Added aggregated `/public/page` endpoint to reduce API chatter
- Dual Flutter entry points instead of single app with admin routes
- JSONB i18n fields instead of separate translation tables (simpler MVP)

---

## 30. Deployment-Readiness Criteria

Before production deployment (future phase):

- [ ] All MVP features implemented and tested
- [ ] Security audit passed
- [ ] SEO meta injection verified with crawler test
- [ ] Placeholder content replaced
- [ ] Environment secrets configured
- [ ] Backup strategy documented
- [ ] Monitoring configured (deferred service)
- [ ] Owner explicit deployment approval

---

## 31. Final Recommendation

**Proceed with implementation** using:

- **Monorepo:** Flutter (dual entry) + FastAPI + PostgreSQL
- **Structured CMS** with section registry
- **Hybrid SEO** via server meta injection
- **Local-first development** at $0 cost
- **14 implementation phases** as defined in the Golden Prompt

Estimated implementation scope: full-stack platform with ~40–60 backend endpoints, ~15 section widgets, ~20 admin screens, design system, tests, CI, Docker, seed data, and documentation.

---

## 32. Approval Section

| Item | Status |
|------|--------|
| Architecture document complete | ✅ |
| Technology decisions documented | ✅ |
| Cost analysis ($0 current phase) | ✅ |
| Deferred paid services register | ✅ |
| Self-critique performed | ✅ |
| Reference analysis complete | ✅ |
| **Implementation approved** | ⏳ **AWAITING YOUR APPROVAL** |

### Approver Actions

Please review this document and reply with:

- **APPROVED** — proceed with full implementation (Phases 1–14)
- **APPROVED WITH CHANGES** — list modifications
- **REJECTED** — list concerns to address

### Decision Gates Requiring Explicit Approval Before Implementation

1. **SEO hybrid approach** — meta injection without separate SSR frontend (recommended)
2. **FastAPI + PostgreSQL** stack (recommended)
3. **Dual Flutter entry points** for public vs admin (recommended)

---

*End of Architecture Document v1.0.0*
