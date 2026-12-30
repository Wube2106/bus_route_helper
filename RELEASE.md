# Bus Route Helper - Milestone 2 Release and Quality Summary

## 1. Project identity

| Item | Value |
|---|---|
| Application | Minibus and Anbessa Bus Route Helper |
| Version | 1.0.0+1 |
| Framework | Flutter |
| Language | Dart |
| Milestone | Milestone 2 |

## 2. Delivered implementation

The Milestone 2 implementation includes:

- Local persistence using Drift and SQLite.
- Database initialization and seeding from the original M1 transport dataset.
- Persistent application preferences using SharedPreferences.
- Firebase Authentication using email and password.
- Cloud Firestore storage for authenticated users' saved journeys.
- Firestore security rules that restrict saved-route access to the authenticated owner.
- A FastAPI backend with REST endpoints, validation, and error handling.
- Flutter HTTP data-source and repository integration for REST route requests.
- A repository fallback that uses local Drift data when the REST service is unavailable.
- Loading, error, and empty-state handling in the application.
- Automated tests for REST data access, repository behavior, route-detail interface states, and accessibility checks.

## 3. Quality verification

The latest integration run also verifies Flutter–FastAPI dataset parity and structural integrity. The checks cover stop and route consistency, ordered route-stop entries, fare-record consistency, coordinate ranges, and duplicate records.

Fare amounts are displayed as sample, unverified values with their recorded dates. Dataset parity is not evidence that the sample fares are current or geographically accurate.

The following results were verified after the latest remediation changes.

| Verification | Verified result | Status |
|---|---|---|
| Flutter automated test suite | 153 tests passed. | PASS |
| Flutter line coverage, excluding generated files | 1,033 of 1,407 executable lines — 73.42% (target: 60%). | PASS |
| Flutter line coverage, including generated files | 1,295 of 2,624 lines — 49.35% (informational). | RECORDED |
| Backend automated tests | 13 passed, 0 failed; 2 dependency deprecation warnings. | PASS |
| Flutter static analysis | `flutter analyze --fatal-infos` - No issues found. | PASS |

Coverage excludes generated `.g.dart`, `.freezed.dart`, and generated-directory files when calculating the required 60% source-line coverage target.

## 4. Accessibility verification

Completed automated M2 checks:

- Six Material 3 theme colour combinations passed their applicable contrast thresholds.
- A source-level colour inventory review was completed.
- 200% text-scaling widget tests passed for all seven inventoried feature screens: Home, Search Results, Map, Route Details, Saved Routes, Sign In, and Compare Routes.
- The Saved Routes test uses a controlled signed-in test account and sample saved route.

These results apply to the documented test scope. Manual TalkBack and device-level checks remain in the final-submission checklist.

See `ACCESSIBILITY.md` for measured contrast ratios and the detailed checklist.

## 5. Application data and security

The project includes the following data-handling measures:

- Local route information is stored using Drift and SQLite.
- Application preferences are stored using SharedPreferences.
- Firebase Authentication manages user accounts.
- Saved journeys are associated with authenticated user accounts.
- Firestore security rules restrict access to the corresponding authenticated owner.
- The REST API is accessed through an HTTP data source and repository abstraction.
- Local Drift data provides a fallback when the REST service is unavailable.
- Firebase configuration and application data-handling information are documented in the project.

## 6. Documentation deliverables

The project includes:

- `README.md` - Project overview, technologies, setup, and execution instructions.
- `MILESTONE.md` - Milestone implementation summary and verification records.
- `AI_USAGE.md` - Responsible AI usage and team accountability.
- `ACCESSIBILITY.md` - Accessibility implementation review and verification checklist.
- `PRIVACY.md` - Privacy policy and data safety information.
- `RELEASE.md` - Milestone 2 quality and release summary.

## 7. Release checklist

| Release requirement | Result | Status |
|---|---|---|
| Drift local persistence | Implemented and covered by automated tests. | PASS |
| REST backend integration | Flutter HTTP data source and repository integration implemented. | PASS |
| Firebase authentication and saved-route storage | Implemented with authenticated-user Firestore rules. | PASS |
| Loading, error, and empty states | Implemented in relevant application screens. | PASS |
| Flutter automated tests | 153 tests passed in the latest full run. | PASS |
| Coverage target | 73.42%, excluding generated files; target is 60%. | PASS |
| Backend tests | 13 tests passed in the latest run. | PASS |
| README setup documentation | Included in project documentation. | PASS |
| Accessibility documentation | Implementation, automated results, and outstanding manual checks are distinguished. | PASS |
| Final Flutter static analysis | `flutter analyze --fatal-infos` reported no issues. | PASS |

## 8. Milestone 2 status

The latest integration verification passed: all 153 Flutter tests and all 13 backend tests passed, and flutter analyze --fatal-infos reported no issues. The previously measured source-line coverage result of 73.42% remains the recorded coverage measurement; it has not been recalculated in this verification.

Automated accessibility widget tests passed at 200% text scaling on all seven inventoried feature screens. The source-level colour inventory review and six selected colour-contrast checks also passed.

**Milestone 2 status: REST integration remediation and automated verification passed.**

## 9. Final submission checks

The following release and device-level items were identified as requiring final verification. They are not claimed as completed.

| Check | Scope | Status |
|---|---|---|
| Application ID | Confirm the final Android application ID and package configuration. | NOT YET VERIFIED |
| Application icon | Verify the final launcher icon on the Android build. | NOT YET VERIFIED |
| Build flavours | Verify the required build-flavour configuration, if applicable. | NOT YET VERIFIED |
| Hosted backend | Verify the deployed backend URL and connectivity from the release build. | NOT YET VERIFIED |
| Android build and installation | Verify a successful Android build and installation on a device. | NOT YET VERIFIED |
| Manual TalkBack testing | Verify screen-reader navigation on an Android device. | NOT YET VERIFIED |
| Runtime platform and system accessibility review | Review relevant device-level surfaces and runtime states. | NOT YET VERIFIED |

## Phase 3 closure

| Check | Result | Status |
|---|---|---|
| Flutter automated tests | 191 passed in the preceding full run | PASS |
| Flutter static analysis | No issues with fatal infos | PASS |
| Release web build | Completed successfully | PASS |
| Live Firebase sign-in and saving | User verified A24 and Tx KRK 002 in Saved Routes | PASS — user verified |
| Live persistence and removal | Both survived restart or reload; removing Tx KRK 002 retained A24 | PASS — user verified |
| Live account isolation | A second account could not see the first account's journeys | PASS — user verified |
| Physical Android GPS | Permission, position marker, bounds and denial checks still require a device | PENDING |

Phase 3 implementation is complete. Physical GPS acceptance remains open for a device-level release check.

## Phase 5 release preparation

Development and production Android flavors, local Firebase emulators, owner-rule tests, CI, and optional release signing configuration are prepared. See ENVIRONMENTS.md and DEPLOYMENT.md for commands and gates.

The supplied production HTTPS endpoint is reachable but serves a stale dataset and lacks the `/ai/suggestion` path; see `DEPLOYMENT.md`. The release keystore file exists and the ignored local properties contain its path and alias, but password entries are blank. No signed production artifact or final-tag CI result is claimed. Live hosted AI acceptance remains pending. Physical GPS acceptance and genuine user testing remain open. The group must save actual runtime screenshots before submission; the slide-by-slide lecturer presentation plan is in `PRESENTATION.md`.

### Phase 5 verification results

| Check | Result |
|---|---|
| Flutter dependency lock and formatting | Passed |
| Flutter tests | 200 passed |
| Flutter analysis with fatal infos | Passed |
| Backend tests | 37 passed |
| Firebase Auth and Firestore emulator rules | Owner access, account isolation and unauthenticated denial passed |
| Local REST startup | 16 routes and 52 stops returned |
| Environment configuration check | Passed |
| Android flavor builds | Both debug builds succeeded; package IDs and generated Firebase project IDs verified |
| Responsive widget tests | Passed at 360px and 900px |
| Git whitespace check | Passed |

Android dependency resolution required a temporary Java trust store containing existing system-trusted public CA certificates on this machine. The debug builds are not signed production releases. Device integration, physical GPS, TalkBack, hosted AI acceptance, production endpoint connectivity and final-tag CI remain unverified.

## Phase 6 verification

The full Flutter suite passed 216 tests with 60.28% unfiltered line coverage. Backend tests passed 37 cases and the Firebase emulator rules suite passed three cases. Browser integration passed against local Firebase emulators. See [QA_PHASE6.md](QA_PHASE6.md) for evidence, limits and remaining requirements. No final tag or release was created.

## Phase 7 final submission preparation

The final submission evidence map is in [FINAL_SUBMISSION_CHECKLIST.md](FINAL_SUBMISSION_CHECKLIST.md). The README now has clean-checkout Flutter, backend and Firebase emulator setup. The privacy data-safety table records storage, purpose, transmission, retention/deletion and security controls. `DECISIONS.md` gives context, alternatives and consequences for the main architectural decisions. `PRESENTATION.md` is the lecturer talk track and demonstration plan. `USER_TEST.md` remains an unfilled template because no genuine final user-test results were provided.

The supplied production URL answers GET requests, but its data and OpenAPI paths do not match this project. The keystore file is present, but local signing password entries are blank. No signed production AAB/APK, final-tag CI result, physical-device GPS/TalkBack result, successful live OpenAI result, or saved runtime screenshots are claimed. Phase 7 verification and remaining external actions are recorded in `FINAL_SUBMISSION_CHECKLIST.md`.
