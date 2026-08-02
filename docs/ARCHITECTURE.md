# Architecture

Notes on how Nexora's four surfaces fit together. This describes structure and reasoning; the
backend, security rules and deployment configuration that implement it are not published here.

## Shape

Four client applications share one Firebase project. Isolation is achieved three ways —
collection namespacing, a dedicated web app per vertical, and a separate App Hosting backend
per vertical — rather than by splitting projects.

```
                    ┌──────────────────────────┐
                    │   Firebase (shared)      │
                    │   Auth · Firestore ·     │
                    │   Storage · Functions    │
                    └────────────┬─────────────┘
                                 │
      ┌──────────────┬───────────┼───────────┬──────────────┐
      │              │           │           │              │
  Flutter app    tonexora.com  teams.    organisers.    (admin console
  Play Store     Next.js 15    tonexora  tonexora       — not published)
                               Next.js16 Next.js 16
```

**Why one project.** Organiser data has to be visible to the Flutter app, the web surfaces and
the admin console simultaneously. Splitting projects would mean cross-project reads or data
duplication; namespacing inside one project keeps a single source of truth. The cost is that
mistakes are cheap to make — which is what the preflight scripts exist to catch.

## The producer/participant seam

The campus-events backend exposes 24 actions. They divide cleanly:

**19 producer actions** — organisation and membership management, event lifecycle
(`createEvent`, `updateEvent`, `submitEventForReview`, `setEventStatus`, `cloneEvent`),
registration and payment administration, waitlist promotion, participant export.

**5 participant actions** — `registerIndividual`, `createTeam`, `joinTeam`,
`cancelRegistration`, `submitPaymentReference`.

This split is load-bearing. The organiser console calls only the 19; the student surfaces call
only the 5. Because the Flutter app never touches producer actions, never writes to the
organisations collection and never reads workspace-mode fields, the organiser vertical could be
lifted onto its own domain and its own hosting backend with no change to the mobile app and no
security-rules change at all.

The shared collections are deliberately **not** namespaced per vertical, because three separate
consumers depend on the current paths. Namespacing them later would break that.

## Deployment preflight

Each vertical ships `scripts/deployment-preflight.mjs`, run before every deploy. It asserts:

- the package name and App Hosting backend id are the vertical's own
- no sibling vertical's backend id or web app id has leaked into configuration
- App Check is initialised
- the app reads the shared campus-event collections rather than a private data blob
- every organiser capability is still reachable from the console
- no participant action has leaked into producer-side code
- no placeholder or fabricated sample content reaches a production surface

A shared Firebase project makes cross-vertical configuration mistakes easy and slow to notice.
Two production incidents motivated this: a listener denied for every role because a Firestore
`list` leaves a discriminator field undefined unless the query restates it — security rules are
not filters — and a remote build failure caused by an unanchored ignore pattern stripping a
source directory that shared a name prefix with an ignored one.

## Flutter client structure

`apps/app` uses a single-library architecture: every file under `lib/` is `part of 'main.dart'`.
One shared scope, no import ceremony between layers, and no circular-dependency management —
at the cost of file-level encapsulation, which is an acceptable trade at this size.

Layers, loosely:

| File | Role |
|---|---|
| `app_core.dart` | Auth state, Firestore stream cache, shared app services |
| `carbon_ui.dart`, `nexora_ui.dart` | Design system — tokens, components, status semantics |
| `shared_widgets.dart` | Cross-feature composites |
| `opportunity_*.dart`, `freelance_*.dart` | Feature domains |
| `campus_event_flow.dart` | Participant-side event registration |
| `ai.dart`, `intelligence.dart` | Classification, drafting, ranking |

**Stream caching.** `sharedAppStream(key, create)` in `app_core.dart` wraps every Firestore
listener so that repeated subscriptions to the same query share one underlying stream and
replay the last value. This removes the rebuild-and-remount flicker that appears when several
widgets independently watch the same document, and caps live listener count. The cache is
cleared on auth change.

**Design tokens.** Spacing, a nine-step type ramp, icon sizes, elevation and motion are all
tokenised rather than expressed as literals, so density and rhythm stay consistent across
feature areas written at different times.

## Web surfaces

`apps/web` renders public listing and marketing routes on the server for SEO, and runs the
authenticated dashboard client-side against Firestore. The Firebase Admin SDK path is lazily
initialised and falls back to the client SDK when credentials are absent, so local development
works without privileged access.

`apps/teams` and `apps/organizers` are structured alike: an auth provider, a data provider that
owns fetching and command dispatch, and a shell component that renders the workspace. Commands
go through a single typed dispatcher rather than being scattered across components, which is
what makes the preflight's capability assertions possible.

## Not published

The Cloud Functions implementing these actions, the Firestore and Storage rules that enforce
the model, their test suites, and all deployment configuration are withheld. See the README.
