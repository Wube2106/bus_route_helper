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

The following results were verified after the latest remediation changes.

| Verification | Verified result | Status |
|---|---|---|
| Flutter automated test suite | 137 tests passed. | PASS |
| Flutter line coverage, excluding generated files | 1,033 of 1,407 executable lines — 73.42% (target: 60%). | PASS |
| Flutter line coverage, including generated files | 1,295 of 2,624 lines — 49.35% (informational). | RECORDED |
| Backend automated tests | 12 passed, 0 failed; 2 dependency deprecation warnings. | PASS |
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
| Flutter automated tests | 137 tests passed in the latest full run. | PASS |
| Coverage target | 73.42%, excluding generated files; target is 60%. | PASS |
| Backend tests | 12 tests passed in the latest run. | PASS |
| README setup documentation | Included in project documentation. | PASS |
| Accessibility documentation | Implementation, automated results, and outstanding manual checks are distinguished. | PASS |
| Final Flutter static analysis | `flutter analyze --fatal-infos` reported no issues. | PASS |

## 8. Milestone 2 status

The REST integration remediation and automated verification passed. The latest Flutter test suite passed all 137 tests, source-line coverage excluding generated files reached 73.42%, Flutter static analysis reported no issues, and all 12 backend tests passed.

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
