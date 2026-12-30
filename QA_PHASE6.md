# Phase 6 quality assurance

## Evidence

| Check | Result |
|---|---|
| Flutter analysis | `flutter analyze --fatal-infos --no-pub` passed with no issues. |
| Flutter coverage | `flutter test --coverage --no-pub --timeout 120s` passed 216 tests. LCOV contains 2,204 covered lines of 3,656 measured lines, or **60.28%**. |
| Backend | `backend/.venv/Scripts/python.exe -m pytest backend/tests -q` passed 37 tests, with two dependency deprecation warnings. |
| Firebase rules | Three tests passed against running Auth and Firestore emulators. They cover owner access, cross-account and unauthenticated denial, unmatched paths, and malformed saved-route writes. |
| Browser integration | Headless Chrome with local Firebase emulators passed the journey, comparison, local AI consent choice, registration, save, sign-out, sign-in, reload and removal flow. Route geometry and map interactions are covered by map widget tests. |
| Responsive and accessibility | Widget checks passed at 360px and 900px, including existing 200% text scaling and selected contrast checks. Icon-only controls inspected have tooltips. Manual TalkBack remains pending. |
| Device location | Fake-service tests passed for granted, denied, permanently denied, services off, undetermined, request failure and timeout. Nearest-stop calculation was tested with a supplied position. Physical GPS and Android permission dialogs remain unverified. |
| AI | Mocked provider tests cover valid responses, rejection, timeout, rate limit and invalid output. Flutter tests cover consent, revocation and local fallback. The reported live request returned `429 provider_rate_limited`; hosted acceptance remains pending. |

Coverage uses every `DA` line in the generated LCOV file, including generated files. Duplicate source/line entries are merged by maximum hit count. No coverage exclusions were added. The initial Phase 6 run measured 2,094 of 3,656 lines, or 57.28%.

## Rubric review

| Area | Evidence and outstanding checks |
|---|---|
| Functionality | Search, ordered journeys, route details, fares, comparison, saved routes and map are implemented and covered by automated tests. |
| Architecture | Feature folders, Riverpod providers, immutable models and repository interfaces are present. Analyzer passed. |
| Data and backend | Drift persistence, REST tests, Firebase Auth and Firestore emulator isolation are verified. Saved-route writes now validate their schema. |
| Testing | Coverage exceeds 60%. Browser integration and automated UI tests passed. Green CI on the final tag remains pending. |
| Device feature | Location outcomes are tested using a fake service. Android permission dialogs and GPS need device verification. |
| AI feature | Consent, disclosure, validation and fallback have automated coverage. Live hosted success remains pending. |
| Accessibility | 360px, 900px, text scaling and selected contrast checks passed. Manual screen-reader testing remains pending. |
| Documentation | Setup, decisions, privacy and AI usage are documented. Real screenshots and user-test evidence remain outstanding. |
| Process | Pull-request authorship, review history and final tagging require the team’s GitHub evidence. No history was changed here. |
| Release | Both debug flavors built in Phase 5. A real production endpoint and signed release artifact remain outstanding. |

This review records evidence and gaps. The team must complete the rubric self-score using its actual process and release evidence before final tagging.

## Repository and UI failure paths

The existing tests and new Phase 6 tests cover local Drift reads and persistence, closed-database errors, REST empty and malformed responses, connection failures, timeouts and server errors, and fallback behavior. Firebase Auth failures are mapped to user messages. Firestore tests cover saved-route round trips, malformed documents, account isolation and emulator rule rejection. Preferences tests cover missing and invalid stored values. In-memory repositories cover empty saved lists and invalid sign-in input.

Home, results, details, comparison, saved routes and map have automated state tests across the existing and new suites. The new screen tests distinguish loading, empty and failed queries. The journey widget test uses the actual seeded Drift dataset with fake Firebase and HTTP to check fares, consent refusal, unavailable AI fallback, revocation, saving and removal. The browser integration uses real Firebase SDKs against local emulators. Its sign-out/sign-in reload verifies remote persistence, with a full process restart still covered by the earlier user-reported live acceptance and local SQLite persistence tests.

**Phase 7 map-navigation update:** the integration test now taps the actual
“View on map” button and asserts that the displayed map route ID matches the
route details screen. A focused route-details widget test also taps the button
and passes. Browser integration was not rerun in Phase 7 because Firebase CLI
16 requires Java 25 and only Java 21 is available.

**Latest Phase 7 local verification:** 217 Flutter tests passed with 2,204 /
3,656 measured lines covered (60.28%). Analyzer and formatting passed. Backend
tests passed 37 cases. Firebase emulator rules passed three tests with JDK 25.
Local API checks confirmed 16 routes, 52 stops, correct detail/fare output, and
the `/ai/suggestion` response contract using a fake provider. Development and
production debug APK flavors built. Flutter web integration is unsupported by
this toolchain, and no Android device or AVD is attached.

## Limits and remaining work

Android device integration and TalkBack require an Android device or emulator. Browser integration does not establish Android permission or physical GPS behavior. Production HTTPS connectivity, a signed production release, live hosted AI acceptance, actual user-testing sessions and final-tag CI remain pending. The existing Phase 5 release instructions cover production configuration. Final tagging, publishing and submission packaging remain outside Phase 6.
