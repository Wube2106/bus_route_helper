# Milestone 1 - Screens, Navigation and State

**Project:** Minibus and Anbessa Bus Route Helper
**Repository:** [https://github.com/Wube2106/bus_route_helper](https://github.com/Wube2106/bus_route_helper)
**Milestone:** 1
**Target tag:** `m1`
**Date:** 27 November 2026

## 1. What is done

The group has completed the main Milestone 1 requirements.

### Project structure

- Organized the application using a feature-first architecture.
- Created `lib/core` for shared application infrastructure.
- Organized features into `domain`, `data`, and `presentation` layers.
- Implemented six features: authentication, comparison, map, routes, saved routes, and search.

### Screens and navigation

- Implemented the home screen and route search.
- Implemented route results and route details.
- Implemented the map screen.
- Implemented route comparison and suggestions.
- Implemented sign-in and registration.
- Implemented saved routes.
- Connected the screens through GoRouter and application navigation.

### State management and data

- Used Riverpod providers for application state.
- Used Freezed models for relevant domain data.
- Implemented in-memory repositories behind repository interfaces.
- Kept the architecture ready for future integration with persistent and remote data sources.

### Testing and manual verification

- Added unit and widget tests covering application features.
- Manually tested the main application flows in Chrome:
  - Home screen and navigation.
  - Searching for routes and viewing results.
  - Opening route details and viewing the map.
  - Comparing routes and viewing suggestions.
  - Signing in, saving routes, opening saved routes, removing them, and signing out.

All five manual verification areas passed.

### Analyzer and automated tests

The following checks were run successfully:



**Analyzer command:**
```
flutter analyze --fatal-infos
```

**Output:**
```
No issues found!
```

**Test command:**
```
flutter test
```

**Output:**
```
00:09 +25: All tests passed!
```

## 2. What is not done

Milestone 1 deliverables are implemented and verified. The following items are planned for Milestone 2 or later and are not required deliverables for Milestone 1:

- Local data persistence across application restarts.
- Integration with the REST web service.
- Firebase Authentication and Cloud Firestore integration.
- Remote data loading, error, and empty states.
- Data-layer tests for the future remote and persistent repositories.

The current application uses in-memory data and does not claim permanent storage.

## 3. Pull request contributions

The following table records the group's merged pull requests and review contributions.

| Member                             | Pull requests authored                                                                                                           | Pull requests reviewed                                                                                                                        |
| ---------------------------------- | -------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- |
| **Wubishet Yitayew** (`Wube2106`)  | #1 Foundation; #3 Home, Results and Details; #5 Suggestion Tie Handling; #7 Map Label Clipping Fix; #8 Journey and Compare Tests | #2 Compare and Route Data; #6 Saved Routes and Sign in                                                                                        |
| **Peter Manas Deng** (`peter3168`) | #4 Map View                                                                                                                      | #2 Compare and Route Data                                                                                                                     |
| **Mahder Hawaz** (`mahderhawaz`)   | #2 Compare and Route Data                                                                                                        | #1 Foundation; #3 Home, Results and Details; #4 Map View; #5 Suggestion Tie Handling; #7 Map Label Clipping Fix; #8 Journey and Compare Tests |
| **Mekrez Demeke** (`markad05`)     | #6 Saved Routes and Sign in                                                                                                      | No submitted review confirmed                                                                                                                 |

**Review record for PR #1:** Mahder Hawaz reviewed the foundation PR and posted an approval comment in the PR conversation before merging. The comment explicitly stated that the foundation PR had been reviewed against the Milestone 1 requirements and was approved. GitHub did not record this as a formal `APPROVED` review submission.



The other listed reviews are confirmed submitted GitHub reviews.

## 4. Group self-assessment

The group assessed its work against the Milestone 1 mini-rubric before tagging the milestone.

| Criterion                                                     | Available points | Self-score | Evidence                                                                                                                                        |
| ------------------------------------------------------------- | ---------------- | ---------- | ----------------------------------------------------------------------------------------------------------------------------------------------- |
| All proposed screens present and navigable                    | 3                | 3          | The main screens and user flows were implemented and manually verified in Chrome.                                                               |
| Feature-first structure; state in providers, not widgets      | 2                | 2          | The application uses `lib/core`, six feature modules, Riverpod providers, Freezed models, and in-memory repositories behind interfaces.         |
| Tests present; analyzer and tests clean                       | 1                | 1          | The full test suite passed 25 tests, and `flutter analyze --fatal-infos` reported no issues.                                                    |
| Repository hygiene: branches, pull requests, readable history | 1                | 1       | The group used feature branches, descriptive commits, and merged pull requests. |
| Individual oral check                                         | 3                | Pending    | The TA will assess each member individually after the milestone deadline.                                                                       |
| **Group self-score**                                          | **7**            | **7**    | **The individual oral check is assessed separately by the TA.**                                                                                 |

## 5. Planned change before Milestone 2

Before Milestone 2, the group plans to replace the current in-memory data sources with persistent and remote data sources. We will introduce local persistence and integrate the REST service and Firebase behind repository interfaces, with appropriate loading, error, and empty states.

## 6. Milestone 1 status

The group has completed the Milestone 1 implementation, automated checks, and manual Chrome verification. The project structure, navigation, state management, tests, and repository workflow have been reviewed against the Milestone 1 requirements.



The group is ready to submit Milestone 1 with the `m1` Git tag.

---

# Milestone 2 - Persistence, Backend, Testing, and Release Preparation

## 1. Implementation summary

Milestone 2 builds on the M1 application with local persistence, user preferences, Firebase services, and an integrated REST data-access layer backed by a FastAPI service.

### Local persistence

- Added Drift with SQLite for persistent stops, routes, route stops, and fares.
- Added database initialization and seeding using the existing M1 sample dataset.
- Configured the route repository provider to use the REST-first fallback repository, with Drift as the local data source.
- Added SharedPreferences persistence for the last search, transport filter, and AI consent preference.

### Firebase integration

- Added Firebase Authentication using email and password.
- Added Cloud Firestore persistence for authenticated users' saved routes.
- Added repository interfaces and providers for authentication and saved routes.
- Added Firestore security rules restricting saved-route access to the authenticated owner.

### REST backend

- Added a FastAPI backend with endpoints for route lists, route details, stop searches, and route suggestions.
- Added request validation and structured error responses.
- Added backend API contract documentation and automated backend tests.
- Added an HTTP client and REST API data source in Flutter for route lists, route details, and stop searches.
- Added a REST route repository that maps API responses to application domain models.
- Added a fallback repository that uses local Drift data when a connection failure prevents the REST service from being reached.
- Added CORS configuration for local Flutter web development and tests for the REST data source, repository, and fallback behavior.

## 2. M2 pull requests

| PR | Author | Reviewer | Work | Status |
|---|---|---|---|---|
| #9 | Wubishet Yitayew | Peter Manas Deng | Drift local persistence | Merged |
| #10 | Mahder Hawaz | Wubishet Yitayew | FastAPI REST backend | Merged |
| #11 | Peter Manas Deng | Wubishet Yitayew | SharedPreferences preferences persistence | Merged |
| #12 | Wubishet Yitayew | Peter Manas Deng | Firebase Authentication and Firestore | Merged |

All four M2 implementation pull requests were merged into `main`.

## 3. Initial M2 evaluation results (historical)

The official merged `main` implementation was checked in the final M2 verification workspace.

| Verification | Result |
|---|---|
| Flutter tests with coverage | 78 passed |
| Flutter static analysis (`flutter analyze --fatal-infos`) | No issues found |
| Backend tests | 12 passed |
| Flutter line coverage | 848 of 2,334 lines - 36.33% |

### Commands used

```bash
flutter analyze --fatal-infos
flutter test --coverage
python -m pytest backend/tests -v
```

The backend test run reported 12 passed tests and 2 deprecation warnings.

These figures record the initial M2 evaluation and are retained as historical results. They do not represent the final remediation verification.

The Flutter coverage result represents the proportion of measured lines executed by the test suite. It does not mean that the same percentage of application features works.

## 4. Documentation

The project includes:

- `README.md` - setup, Firebase configuration, application startup, backend startup, and test instructions.
- `AI_USAGE.md` - disclosure of AI assistance.
- `ACCESSIBILITY.md` - first-pass source-code accessibility audit and pending device checks.
- `PRIVACY.md` - data handling and privacy review.
- `RELEASE.md` - release readiness checklist.
- `backend/API_CONTRACT.md` - REST API contract.

## 5. Milestone 2 deliverables

The group completed the Milestone 2 implementation and merged all four implementation pull requests into `main`.

The delivered work includes:

- Persistent local route data using Drift and SQLite.
- Database initialization and seeding using the original M1 transport dataset.
- Persistent user preferences using SharedPreferences.
- Firebase Authentication with email and password.
- Cloud Firestore storage for authenticated users' saved routes.
- Firestore security rules scoped to authenticated account ownership.
- A FastAPI backend with documented endpoints, request validation, and automated tests.
- Flutter HTTP integration with a REST data source, repository mapping, and local Drift fallback.
- REST data-source, repository, and fallback tests.
- Loading, error, and empty-state handling in the application.
- Automated Flutter and backend test coverage.
- Project setup, AI usage, accessibility, privacy, release, and API documentation.

## 6. Milestone 2 completion status

All four M2 implementation pull requests were merged into main. Subsequent remediation work addressed the REST integration gap identified during the initial evaluation.

The current implementation includes Flutter HTTP communication with the FastAPI backend, REST repository mapping, local Drift fallback on connection failures, and automated tests for these components.

Further Phase 2 data-quality improvements include explicit sample-fare presentation with recorded dates and unverified status, stricter REST response validation, and automated Flutter–FastAPI dataset parity and integrity checks. The parity test compares stops, routes, ordered route-stop entries, and fares. Integrity assertions cover coordinate ranges, route-stop uniqueness, minimum route length, and duplicate fare records.

The dataset remains sample data. Passing parity and structural checks confirms consistency between the Flutter and FastAPI datasets; it does not establish real-world fare or route accuracy.

Additional verification has been performed for loading, error, and empty states; accessibility-related widget behavior; and selected color-contrast combinations.

### Final verification results

| Verification | Result | Status |
|---|---|---|
| Flutter automated tests | 153 passed. | PASS |
| Flutter source-line coverage, excluding generated files | 1,033 / 1,407 — 73.42%; target: 60%. | PASS |
| Flutter line coverage, including generated files | 1,295 / 2,624 — 49.35%; informational. | RECORDED |
| Flutter static analysis | `flutter analyze --fatal-infos` - No issues found. | PASS |
| Backend tests | 13 passed, 0 failed; 2 dependency deprecation warnings. | PASS |
| README setup instructions | Reviewed, including backend and Chrome startup commands. | PASS |
| Automated 200% text scaling | All seven inventoried feature screens passed widget tests. | PASS |

The coverage target is calculated excluding generated Dart files. The historical initial-evaluation results above remain unchanged and should not be confused with these remediation results.

**Milestone 2 status: REST integration remediation and automated verification passed.**

## 7. Final submission checks

The following release and device-level items remain scheduled for final verification. They are separate from the completed M2 implementation and automated verification.

| Check | Scope | Status |
|---|---|---|
| Application ID | Confirm the final Android application ID and package configuration. | NOT YET VERIFIED |
| Application icon | Verify the final launcher icon on the Android build. | NOT YET VERIFIED |
| Build flavours | Verify the required build-flavour configuration, if applicable. | NOT YET VERIFIED |
| Hosted backend | Verify the deployed backend URL and connectivity from the release build. | NOT YET VERIFIED |
| Android build and installation | Verify a successful Android build and installation on a device. | NOT YET VERIFIED |
| Manual TalkBack testing | Verify screen-reader navigation on an Android device. | NOT YET VERIFIED |
| Runtime platform and system accessibility review | Review relevant device-level surfaces and runtime states. | NOT YET VERIFIED |

# Phase 3 — Implementation and acceptance closure

The application uses the selected GTFS dataset with 16 routes and 52 original stops. Passenger grouping produces 50 choices while preserving route-specific stop IDs and ordering. Journey search, four popular destinations, route-specific confirmed fares, and maps using available GTFS geometry are implemented. Incomplete geometry is identified in the map.

Save provides loading, success and error feedback. Firebase Authentication and user-scoped Firestore storage support saved journeys. The user manually verified live sign-in, saving A24 and Tx KRK 002, viewing both entries, persistence after restart or reload, removing Tx KRK 002 while retaining A24, and isolation from a second account.

| Route | Anbessa | Minibus |
|---|---:|---:|
| A24 | 20 ETB | 40 ETB |
| Tx KRK 002 | 15 ETB | 30 ETB |

The preceding automated verification passed 191 Flutter tests, static analysis with fatal infos, and the release web build. Physical Android GPS acceptance remains outstanding. Phase 3 implementation and documentation are closed with that device check recorded separately.

## Phase 6 quality assurance

The full Flutter coverage run passed 216 tests and measured 2,204 of 3,656 lines (60.28%). Backend and Firebase emulator tests passed. Browser integration exercised the local emulator account and journey flows. See [QA_PHASE6.md](QA_PHASE6.md) for rubric evidence and remaining device, deployment and submission checks. Final tagging and release preparation remain outside this phase.

# Final submission readiness — Phase 7

## Milestone status

| Milestone | Status | Evidence |
|---|---|---|
| M1 | Historical milestone record retained | M1 implementation, test output and PR history are recorded above. |
| M2 | Historical milestone record retained | M2 implementation and remediation evidence are recorded above. |
| Final | Implementation and Phase 6 automated QA are recorded; submission gates remain | `QA_PHASE6.md`, `RELEASE.md` and `FINAL_SUBMISSION_CHECKLIST.md` identify the final test, deployment, device and GitHub-tag evidence. |

## Final rubric evidence review

The table below maps the official final rubric to the evidence currently in this repository. A numeric self-score is deliberately left for the group to confirm against its full process history and live evidence; the status column records what is actually verified and what remains open.

| Rubric area | Points | Evidence available | Current status / scoring limit |
|---|---:|---|---|
| Functionality | 20 | Route/fare, empty/error, saved journey and browser journey-flow tests; Phase 3 live Firebase save, persistence, removal and account-isolation acceptance | Automated and reported user acceptance exist; final submission rerun and genuine Phase 7 user test are still needed for a complete top-level claim. |
| Architecture and code quality | 15 | Feature-first structure, Riverpod, immutable models, repository interfaces and Phase 6 analyzer result | Phase 6 analyzer passed; rerun on the final reviewed working tree. |
| Data and backend | 15 | Drift, REST and Firebase repositories; route parity; owner-scoped Firestore rules; emulator tests | The supplied live HTTPS endpoint responds, but returns 12 routes/18 stops and 404 for a selected GTFS route; it is stale relative to the 16-route/52-stop asset. Render redeploy access is required. |
| Testing | 15 | 216 Flutter tests, 60.28% measured coverage, 37 backend tests, 3 rules tests and browser integration in `QA_PHASE6.md` | Phase 6 evidence passes the 60% target; final-tag CI is pending because the group creates that tag. |
| Device feature | 5 | Location behind a service interface; fake tests cover granted, denied, permanently denied, services off, request failure and timeout | Automated checks passed; physical Android GPS and permission dialog checks are pending. |
| AI feature | 5 | Explicit consent, disclosure, validated hosted decision, local fallback and mocked provider failure tests | Automated checks passed; the only reported live hosted request returned `429 provider_rate_limited`. |
| User experience and accessibility | 10 | Responsive widget checks at 360px and 900px, 200% text scaling and selected contrast checks | Automated scope passed; physical TalkBack verification and genuine runtime screenshots are pending. |
| Documentation | 5 | README, architecture diagram, decisions, AI usage, privacy/data-safety table, release and QA documentation | Setup and records are present; screenshot evidence and real user-test record remain open. |
| Process | 5 | M1 and M2 PR author/reviewer history appears in the historical record above | Final-milestone review evidence for every member is not confirmed here; the group must inspect GitHub history before scoring. |
| Release | 5 | Development and production flavors, separate IDs, emulator separation, app icon/splash and release configuration | Phase 5 debug builds passed. The URL and keystore file exist, but the deployed API is stale and local signing properties are empty; no signed release artifact exists. |

## Phase 7 verification and boundaries

The latest current-tree verification passed 217 Flutter tests with 2,204 / 3,656
measured lines covered (60.28%), `flutter analyze --fatal-infos --no-pub`,
formatting, 37 backend tests, and three Firebase emulator rules tests using JDK
25. The local API contract check returned 16 routes, 52 stops, correct route
details/fare, and a hosted-AI contract response using a fake provider. Both
development and production debug APK flavors built. The route-details “View on
map” tap-through widget test passed. Browser integration is not supported for
web tests in this Flutter version; there is no Android device/AVD attached. The supplied HTTPS API responds,
but its live dataset is incomplete and its schema lacks the Flutter hosted-AI
path. The keystore exists and its local path/alias are configured, but the
password entries are blank and no Android device is connected. Therefore no signed APK/AAB, release-ready
production connectivity, physical GPS/TalkBack, successful live OpenAI
response, or green final-tag CI result is claimed. An editable eight
slide deck is available at
`presentation/Bus_Route_Helper_Final_Presentation.pptx`; it has labelled
screenshot placeholders pending genuine runtime captures.

Genuine user testing is also pending. `USER_TEST.md` contains a ready-to-fill session record and must be completed from actual participants before submission.
