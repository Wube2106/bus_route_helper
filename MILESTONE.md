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

Additional verification has been performed for loading, error, and empty states; accessibility-related widget behavior; and selected color-contrast combinations.

### Final verification results

| Verification | Result | Status |
|---|---|---|
| Flutter automated tests | 123 passed. | PASS |
| Flutter source-line coverage, excluding generated files | 1,033 / 1,407 — 73.42%; target: 60%. | PASS |
| Flutter line coverage, including generated files | 1,295 / 2,624 — 49.35%; informational. | RECORDED |
| Flutter static analysis | `flutter analyze --fatal-infos` - No issues found. | PASS |
| Backend tests | 12 passed, 0 failed; 2 deprecation warnings. | PASS |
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
