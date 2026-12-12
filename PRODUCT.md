# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

Mixed audience of hobbyist, student and working street photographers. They use Strato on a phone while out on a walk, with short sessions in the street, often without a reliable connection.

## Product Purpose

Strato gives street photographers one curated prompt to act on, plus a full catalogue to browse when they want a specific kind of exercise. Success means the person leaves the screen and starts shooting quickly, in their own language, with their theme and settings remembered.

## Positioning

A small, offline, bilingual deck of curated street-photography prompts: no accounts, no feed, no social graph. The Android app is primary; the web build deliberately keeps the same phone-width layout rather than becoming a desktop web app.

## Operating Context

- Used one-handed on a phone, outdoors, between shots.
- The web version is deployed to Cloudflare Pages and opened on phones and desktops; on desktop it is framed at mobile width.
- Works fully offline on Android: prompts and fonts are bundled, settings stay on the device.
- The web build is an online preview; offline use is an Android promise, not a web one.
- iOS is deferred; the scaffold exists but is not an active target.

## Capabilities and Constraints

- Random mode draws one challenge and never immediately repeats the previous one; the app opens on a challenge.
- Catalogue mode lists every challenge; each opens a detail card with field notes.
- Challenges have stable numbers, optional durations in minutes/hours/days (or no limit), and English/Spanish title, description and tips.
- Light, dark and system themes; English, Spanish or system language; both persisted on device.
- No backend, accounts, uploads, photo storage or community features, by design.

## Brand Commitments

- Established name: Strato.
- Visual authority is `DESIGN.md`: monochrome editorial, gallery-grade, photography-first, Oswald display type and Hind body type.
- English and Spanish are first-class languages with equal content.

## Evidence on Hand

- `assets/challenges.json` holds eight real, bilingual challenges.
- `DESIGN.md` documents the visual system.
- Live web build: https://strato-8vt.pages.dev.
- No user accounts, testimonials, usage data or photography assets are on hand.

## Product Principles

1. The prompt is the product: everything else recedes.
2. Get out shooting in one tap, not one onboarding flow.
3. Work offline and remember the person's choices.
4. Speak the user's language, including challenge content.
5. Keep the tool small: no social or account machinery unless product truth changes.
