# Nexora

A student-first opportunity network — hackathons, internships, competitions, freelance work,
team formation and verifiable builder profiles. Built and operated by
[Provaris](https://tonexora.com).

Live at **[tonexora.com](https://tonexora.com)**, on the Play Store as
`com.linktechnologies.nexora`, with two additional verticals at
**teams.tonexora.com** and **organisers.tonexora.com**.

---

> ### ⚠️ This repository is intentionally incomplete
>
> It is a **showcase of source code**, not a distribution. It cannot be built or run, and that
> is deliberate — backend services, Firestore security rules, deployment configuration and all
> credentials are withheld.
>
> If you clone this and run `flutter pub get` or `npm install`, the build **will fail** on
> missing Firebase configuration. That is the intended behaviour, not a bug to report.
>
> See [What's not here](#whats-not-here) and [LICENSE](LICENSE).

---

## What Nexora does

Students lose opportunities to tab-hopping — hackathons on one site, internships on another,
research programmes buried in university pages, deadlines tracked in a notes app. Nexora
consolidates discovery, application tracking and proof-of-work into one place, then adds the
two things a listings site cannot: **team formation** and a **verifiable builder profile** that
carries evidence rather than claims.

For organisers — schools, colleges, student clubs — it provides self-serve event hosting:
publish a competition, take registrations, manage payments and check-ins, export participants.

## The four surfaces

| Surface | Audience | Stack |
|---|---|---|
| **`apps/app`** | Students, mobile | Flutter 3.12, Dart, Firebase |
| **`apps/web`** | Students, web + public marketing | Next.js 15, React 19, TypeScript |
| **`apps/teams`** | Team workspaces, mentors | Next.js 16, React 19, TypeScript |
| **`apps/organizers`** | Event organisers | Next.js 16, React 19, TypeScript |

All four share a single Firebase project, isolated by collection namespace and by dedicated
App Hosting backends per vertical. See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

### `apps/app` — the Flutter client

Version 1.2.2+7. Roughly 40,000 lines of Dart across 24 files, using a deliberate
**single-library architecture**: every file is `part of 'main.dart'`, giving the whole app one
shared scope with no import ceremony between layers.

Feature areas: opportunity discovery and filtering, application tracking, freelance
marketplace, proof-of-work profiles, team formation, campus event registration, recruiter
search, and an AI layer for classification and drafting.

The design system lives in `lib/carbon_ui.dart` and `lib/nexora_ui.dart` — tokenised spacing,
a nine-step type ramp, motion and elevation scales, with a shared Firestore stream cache in
`lib/app_core.dart` that de-duplicates 61 live listeners.

### `apps/web` — the student site

55 routes across marketing, dashboard, public profiles and a resources section. Server
components render public listing pages; the dashboard is client-side against Firestore.

### `apps/teams` — team workspaces

Channels, membership and roles, mentor feedback, and a public showcase surface. Role logic
lives in `src/domain/permissions.ts` with its behaviour pinned by tests in `tests/`.

### `apps/organizers` — the organiser vertical

A producer-side console over the shared campus-events backend: organisations and members,
event lifecycle from draft through review to publication, registrations, payment states,
waitlist promotion and participant export.

## Architecture notes

The piece worth reading about is the **producer/participant seam**. The campus-events backend
exposes 24 actions, split 19 producer / 5 participant. The organiser console drives only the
19; the 5 participant actions (`registerIndividual`, `createTeam`, `joinTeam`,
`cancelRegistration`, `submitPaymentReference`) belong exclusively to the student surfaces.

That split is what let the organiser vertical be extracted onto its own domain and its own
hosting backend without touching the Flutter app, without a security-rules change, and without
namespacing the shared collections that three other consumers depend on.

Each vertical also ships a **deployment preflight** — a script that asserts the app is wired to
its own hosting backend and its own web app, and fails the deploy if configuration from a
sibling vertical leaks in. It exists because a shared Firebase project makes cross-vertical
mistakes cheap to make and expensive to discover.

More in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## What's not here

Withheld deliberately, and excluded by [.gitignore](.gitignore):

- **Backend** — all Cloud Functions source, including the campus-events API
- **Security model** — Firestore and Storage rules, their indexes, and the rules test suites
- **Deployment configuration** — `firebase.json`, `.firebaserc`, `apphosting.yaml`, container
  and build configuration
- **Credentials** — every `.env`, the Android signing keystore, Firebase service configuration
  and generated options files
- **The admin console** — omitted in full, along with its privilege model
- **Operational runbooks** — DNS, release signing, launch and security procedures
- **Business data** — outreach lists, contact data and anything containing personal information
- **Binaries and assets** — release bundles, marketing assets, generated media

## Licence

**All rights reserved.** This code is publicly viewable for review and evaluation only.
Redistribution, derivative works, commercial use and use as machine-learning training data are
all expressly prohibited. See [LICENSE](LICENSE) for the full terms.

© 2026 Akshit Singh Walia / Provaris.
