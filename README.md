<div align="center">

<img src="docs/nexora-logo.png" width="96" height="96" alt="Nexora">

<h1>Nexora</h1>

**A student-first opportunity network.**

Hackathons, internships, competitions, freelance work, team formation<br>and verifiable builder profiles — in one place.

<br>

[![Web](https://img.shields.io/badge/web-tonexora.com-2B68FF?style=flat-square&labelColor=0B0C10)](https://tonexora.com) [![Teams](https://img.shields.io/badge/teams-teams.tonexora.com-2B68FF?style=flat-square&labelColor=0B0C10)](https://teams.tonexora.com) [![Organisers](https://img.shields.io/badge/organisers-organisers.tonexora.com-2B68FF?style=flat-square&labelColor=0B0C10)](https://organisers.tonexora.com)

![Flutter](https://img.shields.io/badge/Flutter-3.12-45D1FD?style=flat-square&logo=flutter&logoColor=white&labelColor=0B0C10) ![Next.js](https://img.shields.io/badge/Next.js-15%20%2F%2016-FFFFFF?style=flat-square&logo=nextdotjs&logoColor=white&labelColor=0B0C10) ![React](https://img.shields.io/badge/React-19-61DAFB?style=flat-square&logo=react&logoColor=white&labelColor=0B0C10) ![TypeScript](https://img.shields.io/badge/TypeScript-5-3178C6?style=flat-square&logo=typescript&logoColor=white&labelColor=0B0C10) ![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=flat-square&logo=firebase&logoColor=white&labelColor=0B0C10) ![Licence](https://img.shields.io/badge/licence-all%20rights%20reserved-D14A5A?style=flat-square&labelColor=0B0C10)

<sub>Built and operated by <a href="https://tonexora.com">Provaris</a> · Play Store <code>com.linktechnologies.nexora</code></sub>

</div>

<br>

> [!WARNING]
> **This repository is intentionally incomplete.**
>
> It is a *showcase of source code*, not a distribution. It cannot be built or run, and that is
> deliberate — backend services, Firestore security rules, deployment configuration and all
> credentials are withheld.
>
> Cloning this and running `flutter pub get` or `npm install` **will fail** on missing Firebase
> configuration. That is the intended behaviour, not a bug to report.
>
> See [What's not here](#whats-not-here) and [LICENSE](LICENSE).

<br>

## The problem

Students lose opportunities to tab-hopping. Hackathons live on one site, internships on another,
research programmes are buried in university pages, and deadlines end up in a notes app.

Nexora consolidates discovery, application tracking and proof-of-work into one place — then adds
the two things a listings site cannot:

<table>
<tr>
<td width="50%" valign="top">

### Team formation

Find collaborators, run the project in a shared workspace, and publish the result as a showcase.

</td>
<td width="50%" valign="top">

### Verifiable profiles

A builder profile that carries evidence of shipped work rather than claims about it.

</td>
</tr>
</table>

For organisers — schools, colleges and student clubs — it adds self-serve event hosting: publish
a competition, take registrations, manage payments and check-ins, export participants.

<br>

## The four surfaces

| Surface | Audience | Stack |
|:--|:--|:--|
| **[`apps/app`](apps/app)** | Students · mobile | Flutter 3.12 · Dart · Firebase |
| **[`apps/web`](apps/web)** | Students · web and public marketing | Next.js 15 · React 19 · TypeScript |
| **[`apps/teams`](apps/teams)** | Team workspaces and mentors | Next.js 16 · React 19 · TypeScript |
| **[`apps/organizers`](apps/organizers)** | Event organisers | Next.js 16 · React 19 · TypeScript |

All four share a single Firebase project, isolated by collection namespace and by dedicated App
Hosting backends per vertical.

<details>
<summary><b>What each surface contains</b></summary>

<br>

### `apps/app` — the Flutter client

Version 1.2.2+7. Roughly 40,000 lines of Dart across 24 files, using a deliberate
**single-library architecture**: every file is `part of 'main.dart'`, giving the whole app one
shared scope with no import ceremony between layers.

Feature areas: opportunity discovery and filtering, application tracking, freelance marketplace,
proof-of-work profiles, team formation, campus event registration, recruiter search, and an AI
layer for classification and drafting.

The design system lives in `lib/carbon_ui.dart` and `lib/nexora_ui.dart` — tokenised spacing, a
nine-step type ramp, motion and elevation scales — with a shared Firestore stream cache in
`lib/app_core.dart` that de-duplicates 61 live listeners.

### `apps/web` — the student site

55 routes across marketing, dashboard, public profiles and a resources section. Server components
render public listing pages; the dashboard runs client-side against Firestore.

### `apps/teams` — team workspaces

Channels, membership and roles, mentor feedback, and a public showcase surface. Role logic lives
in `src/domain/permissions.ts`, with its behaviour pinned by tests in `tests/`.

### `apps/organizers` — the organiser vertical

A producer-side console over the shared campus-events backend: organisations and members, event
lifecycle from draft through review to publication, registrations, payment states, waitlist
promotion and participant export.

</details>

<br>

## Architecture

The piece worth reading about is the **producer/participant seam**.

The campus-events backend exposes 24 actions, split 19 producer / 5 participant. The organiser
console drives only the 19. The five participant actions — `registerIndividual`, `createTeam`,
`joinTeam`, `cancelRegistration`, `submitPaymentReference` — belong exclusively to the student
surfaces, where the student is the authenticated user.

That split is what let the organiser vertical be extracted onto its own domain and its own
hosting backend **without** touching the Flutter app, **without** a security-rules change, and
**without** namespacing the shared collections that three other consumers depend on.

Each vertical also ships a **deployment preflight** — a script that asserts the app is wired to
its own hosting backend and its own web app, and fails the deploy if configuration from a sibling
vertical leaks in. It exists because a shared Firebase project makes cross-vertical mistakes cheap
to make and expensive to discover.

<p>→ <a href="docs/ARCHITECTURE.md"><b>Full architecture notes</b></a></p>

<br>

## Repository layout

```
nexora/
├── apps/
│   ├── app/          Flutter client      — lib/, test/, pubspec.yaml
│   ├── web/          Student site        — Next.js 15
│   ├── teams/        Team workspaces     — Next.js 16
│   └── organizers/   Organiser console   — Next.js 16
├── docs/
│   └── ARCHITECTURE.md
└── LICENSE
```

<br>

## What's not here

Withheld deliberately, and excluded by [`.gitignore`](.gitignore):

<details>
<summary><b>The full list of exclusions</b></summary>

<br>

| Withheld | Why |
|:--|:--|
| **Backend** | All Cloud Functions source, including the campus-events API |
| **Security model** | Firestore and Storage rules, their indexes, and the rules test suites |
| **Deployment configuration** | `firebase.json`, `.firebaserc`, `apphosting.yaml`, container and build configuration |
| **Credentials** | Every `.env`, the Android signing keystore, Firebase service configuration and generated options files |
| **The admin console** | Omitted in full, along with its privilege model |
| **Operational runbooks** | DNS, release signing, launch and security procedures |
| **Business data** | Outreach lists, contact data, and anything containing personal information |
| **Binaries and assets** | Release bundles, marketing assets, generated media |

</details>

<br>

## Licence

**All rights reserved.**

This code is publicly viewable for review and evaluation only. Redistribution, derivative works,
commercial use, and use as machine-learning training data are all expressly prohibited. See
[LICENSE](LICENSE) for the full terms.

<br>

<div align="center">
<sub>© 2026 Akshit Singh Walia · Provaris</sub>
</div>
