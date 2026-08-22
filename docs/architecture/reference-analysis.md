# Reference Website Analysis — drsushmitaroy.com

**Date:** 2026-08-22  
**Purpose:** Inform architecture and IA — not a design clone target.

## Site Overview

| Attribute | Value |
|-----------|-------|
| URL | https://drsushmitaroy.com/ (canonical: sushmitaeyecare.com) |
| Type | Single-page professional medical portfolio |
| Stack | Bootstrap 5, jQuery, WOW.js, static HTML |
| Primary goal | Patient conversion (appointments, calls) |

## Navigation

- Sticky top bar: logo, Home, About, Services, Videos, Contact
- Primary CTA: "Call for Appointment" (tel link)
- Mobile: collapsible hamburger menu

## Section Inventory (Home Page)

1. **Hero** — badges ("Accepting new patients"), name, specialty headline, bio snippet, 3 stat counters, consultation CTA, portrait image
2. **Contact/Appointment block** — phone, email, Facebook, Instagram cards; chamber info card with hours; Google Maps iframe
3. **About** — section badge, H1 title, multi-paragraph bio, career objective, consultation hours card, photo, phone callout
4. **Services** — 7+ service cards with image, title, subtitle, description
5. **Videos** — Facebook reel iframe embeds (3 columns)
6. **Qualifications** — MBBS, BCS (Health), D.O. credential cards
7. **Testimonials** — carousel with star rating, quote, avatar, name, category label
8. **CTA banner** — headline, description, call button, trust badges
9. **Footer** — logo, credentials, address, phone, email, social, service links, schedule, copyright

## SEO Implementation (Reference)

- Title, meta description, keywords, canonical URL
- Open Graph + Twitter Card tags
- JSON-LD `Physician` schema with address, hours, geo, sameAs
- Google Tag Manager

## Visual Design Notes

- Palette: deep navy (#0B2F69), teal accent (#02ACD7), warm off-white background
- Typography: Montserrat (body), Cormorant Garamond (headings)
- Components: rounded pills for section badges, card shadows, gradient CTA backgrounds
- Motion: WOW.js scroll fade-ins

## Retain Conceptually

- Strong hero with trust signals and stats
- Early contact/conversion block
- Service grid with imagery
- Social proof (testimonials)
- Location + hours + map
- Persistent phone CTA

## Improve in Our Platform

| Reference Limitation | Our Solution |
|---------------------|--------------|
| All content hard-coded in HTML | Full CMS/database |
| Medical terminology throughout | Profession-agnostic labels |
| Fixed section order | Configurable section registry |
| No admin panel | Complete admin CMS |
| Bootstrap template aesthetic | Premium custom design system |
| Static SEO only | Hybrid meta injection for Flutter Web |
| No draft/publish | Draft → preview → publish workflow |

## Sections NOT Required in MVP

- Medical appointment booking system (generic contact/consultation request sufficient)
- Profession-specific schema (use configurable Person/ProfessionalService)
