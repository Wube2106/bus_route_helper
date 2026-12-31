# Final lecturer presentation

Editable slide deck: [Bus Route Helper final presentation](presentation/Bus_Route_Helper_Final_Presentation.pptx).
The deck has eight slides and labelled screenshot placeholders; no runtime
screenshots were supplied or fabricated.

**Length:** 12 minutes plus 5 minutes for questions. Keep the deck to eight
slides. Every team member should present at least one section and be ready to
answer about any feature.

## Slide 1 — Bus Route Helper

Find and compare Anbessa and Minibus journeys in Addis Ababa. The app keeps
GTFS stop IDs and route order while making station choices readable.

**Opening:** “This project helps passengers compare practical journeys, route
stops and confirmed fares, then save a journey for later.”

## Slide 2 — The passenger problem

- Repeated station names can hide distinct stops and route connections.
- Passengers need a forward-valid route segment, its fare and where it goes.
- Useful mobile journeys should remain available after a search or sign-in.

**Audience:** passengers choosing between Anbessa and Minibus services.

## Slide 3 — Main user stories

1. Choose an origin and destination and see supported forward journeys.
2. Compare alternatives using only fares confirmed for that route, transport
   type and endpoint pair.
3. Open the route map and inspect stops and available GTFS geometry.
4. Sign in, save a journey, return to Saved Routes and remove it.
5. Ask for an optional AI suggestion after consent; use local suggestions if
   consent is declined or the hosted provider is unavailable.

## Slide 4 — Architecture and data flow

```mermaid
flowchart LR
  Screens[Flutter screens] --> State[Riverpod providers]
  State --> Local[Drift / SQLite]
  State --> Preferences[SharedPreferences]
  State --> Rest[FastAPI REST]
  Rest --> GTFS[Selected GTFS JSON and confirmed fares]
  State --> Auth[Firebase Authentication]
  State --> Saved[Cloud Firestore saved journeys]
  State -->|after consent| AI[FastAPI hosted AI]
  AI --> Model[OpenAI Responses API]
```

The importer and backend read the same selected GTFS asset. Firestore rules
scope saved routes to the authenticated owner. The model can select validated
candidates; it does not supply fare facts.

## Slide 5 — Demonstration run sheet

1. On Home, choose Mexico and Megenagna; show the grouped stations retain
   their underlying stop IDs.
2. Search and compare an Anbessa and Minibus option; point out the route and
   transport-specific fare.
3. Open details and the map; show stops and available geometry. Mention the
   incomplete-geometry notices for C17 and Tx Gl 009 if those routes are in
   the live build.
4. Save A24, open Saved Routes, then remove it. Use the local emulator for
   repeatable classroom demonstration.
5. Show AI consent and explain that local suggestions work without consent.
6. Show one error case, such as unavailable provider or network, and the
   app's fallback/message.

Do not present proposed UI sketches as runtime screenshots. A live or
recorded demonstration needs genuine captures from the build being submitted.

## Slide 6 — Verification evidence

- Latest integrated current-tree run: 221 Flutter tests passed; 2,225 / 3,688
  measured lines, **60.33%** coverage. Flutter analysis and formatting passed.
- Backend suite: 37 passed. Three Firebase emulator rules tests passed with
  JDK 25. Live HTTPS API checks returned 16 routes, 52 stops, A24 detail/fare,
  and the `/ai/suggestion` path. The local AI contract check used a fake provider.
- Android integration CI now waits for emulator and package-manager readiness
  and avoids automatic uninstall. The updated workflow has not yet run on GitHub.
- A signed production APK was built locally and verified with `apksigner`.
- CORS from the actual web origin and a live hosted-AI response remain
  unverified.
- Responsive checks passed at 360px and 900px; 200% text scaling and selected
  contrast checks passed.
- CI is configured, but the final-tag run is pending.

Source: `QA_PHASE6.md` and `FINAL_SUBMISSION_CHECKLIST.md`. Browser integration
has prior Phase 6 evidence; it was not rerun in Phase 7 because of the Java
version blocker.

## Slide 7 — AI, privacy and device behavior

- AI consent is explicit; requests contain selected route/stop facts and
  preference, not account credentials or Firebase tokens.
- The API validates choices against confirmed routes and fares; a local
  suggestion path remains available.
- Location uses a service interface and fake tests cover permission and
  service failure states.
- Physical GPS/TalkBack checks are not complete. The prior hosted AI request
  received `429 provider_rate_limited`; successful live hosted output is not
  claimed.

## Slide 8 — Reflection and release gates

- Technical choices: preserve GTFS identity/order, separate local data from
  remote services, and validate model output against confirmed facts.
- Explain one implementation choice the team is proud of and one change it
  would make after real user feedback.
- Before release: capture genuine screenshots, finish user testing, provide
  production HTTPS URL and signing credentials, verify a signed production
  artifact, then confirm CI on the final tag.

**Questions:** be prepared to trace a search from the Home selection through
provider, repository, data source and rendered journey.
