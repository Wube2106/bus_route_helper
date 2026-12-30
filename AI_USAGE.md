# AI Usage — Minibus and Anbessa Bus Route Helper (Milestone 1)

## 1. AI Tools Used

- **ChatGPT:** Used to clarify Flutter concepts, explore architectural approaches, understand Riverpod, Freezed, and GoRouter, troubleshoot development issues, and improve documentation.
- **Claude:** Used for further technical explanations, discussing alternative solutions, and resolving development challenges.
- **Gemini:** Used to explore technical concepts, obtain additional explanations, and consider alternative implementation approaches.

## 2. Areas of AI Assistance

- **Application Organization:** AI tools helped explain feature-first architecture, the separation of application features, and the purpose of `lib/core/` and `lib/features/`.
- **Screen Navigation:** AI assistance was used to understand GoRouter, navigation between application screens, route configuration, and authentication-related navigation.
- **Application State and Data Handling:** AI tools helped clarify Riverpod providers, repository interfaces, in-memory data sources, and Freezed models.
- **Interface Design:** AI suggestions helped evaluate screen layouts, improve navigation consistency, and consider the overall user experience.
- **Issue Investigation and Testing:** AI tools assisted with interpreting errors, understanding test results, investigating analyzer warnings, and exploring possible fixes.
- **Project Records:** AI assistance was used to prepare and organize project documentation, including `PROPOSAL.md`, `MILESTONE.md`, and `AI_USAGE.md`.

## 3. Implementation Checks and Team Accountability

- AI tools were used to support learning, technical discussions, problem-solving, and development guidance.
- Team members remained responsible for implementation choices, reviewing changes, and completing project work.
- The application was checked using `flutter analyze --fatal-infos` and `flutter test`.
- The confirmed automated test run completed successfully with **25 passing tests**.
- Static analysis completed with **no issues found**.
- Every team member is responsible for understanding their contributions and being able to explain, test, and maintain their work during the individual oral assessment.

## 4. Principles for Using AI Responsibly

The team used AI as a supporting resource throughout development, not as a substitute for technical understanding or individual responsibility. AI assistance helped clarify unfamiliar concepts, investigate problems, compare possible solutions, and improve development decisions. The team retained responsibility for the final implementation, testing, and quality of the application.

---

# AI Usage — Milestone 2

## 1. Purpose of AI Assistance

During Milestone 2, the team used AI tools as supplementary resources to support technical learning, problem-solving, and development discussions.

The team remained responsible for completing the required project work. AI assistance did not replace the team's implementation responsibilities, technical decisions, collaboration, or understanding of the application.

## 2. AI Tools Used

- **ChatGPT:** Used for technical explanations, troubleshooting, exploring possible solutions, interpreting test results, and documentation support.

## 3. Areas of AI Assistance

AI tools provided support in the following areas:

- **Local Persistence:** Explaining Drift, SQLite, database tables, initialization, data seeding, and repository concepts.
- **Application Integration:** Discussing repository interfaces, provider configuration, and integration issues between project components.
- **Firebase:** Explaining Firebase Authentication, Firestore data organization, and security-rule concepts.
- **REST API:** Clarifying FastAPI concepts, endpoint behavior, request validation, and API testing.
- **User Preferences:** Explaining SharedPreferences and approaches to storing application preferences.
- **Testing and Debugging:** Helping interpret test failures, analyzer messages, backend test results, and coverage reports.
- **Documentation:** Supporting the preparation and review of project documentation, including README.md, MILESTONE.md, ACCESSIBILITY.md, PRIVACY.md, and RELEASE.md.

These describe the topics where AI provided assistance. They do not mean that AI independently completed the corresponding project requirements.

## 4. Team Responsibilities and Ownership

The team members were responsible for the actual development and completion of Milestone 2, including:

- Understanding the milestone requirements and planning the work.
- Dividing responsibilities and implementing assigned components.
- Making and reviewing technical decisions.
- Integrating the different project contributions.
- Running tests and examining their results.
- Reviewing and adapting proposed solutions to the project's requirements.
- Preparing and reviewing the final project deliverables.

AI suggestions were treated as supporting material. The team remained responsible for evaluating their correctness and deciding whether they were appropriate for the project.

## 5. Verification Results

The team performed automated verification during Milestone 2. The recorded results include:

- **Flutter tests:** 137 passed.
- **Flutter static analysis:** No issues found.
- **Backend tests:** 12 passed.
- **Flutter line coverage:** 1,033 of 1,407 measured lines (73.42%).

These figures represent the team's recorded verification results. AI tools did not independently certify the implementation or its quality.

## 6. Responsible AI Use

The team used AI to support learning, investigate problems, discuss possible improvements, and organize documentation. The team retained responsibility for the implementation and final decisions.

Each member is responsible for understanding their own contributions and being able to explain, test, and maintain their work during the individual assessment.

**The student team remains responsible for the submitted implementation, its technical decisions, and the quality of the final project.**

## Phase 5 assistance record

Codex provided implementation and documentation assistance. The team should review these changes and be prepared to explain the configuration and verification decisions.

| Files | Assistance and verification |
|---|---|
| `lib/core/config/app_environment.dart`, `firebase_environment.dart`, `api_config.dart`, `lib/main.dart` | Generated environment selection and Firebase initialization changes. Analysis initially caught a missing `appFlavor` import, which was corrected. Environment tests and analysis passed. |
| `android/app/build.gradle.kts`, `android/key.properties.example`, Android resource and manifest files | Assisted with flavors, signing placeholders, icon and splash configuration. Android build verification is recorded in `RELEASE.md`. No private key was generated. |
| `firebase.json`, `firebase_tests/rules_test.py` | Assisted with emulator configuration and owner-isolation tests. The first emulator startup encountered an occupied port; dedicated ports resolved it. The local emulator rules test passed. |
| `backend/app/config.py`, `backend/app/__init__.py`, `backend/app/main.py`, `backend/tests/test_config.py`, dependency files | Assisted with environment loading and CORS configuration. Backend tests and local HTTP checks passed. |
| `.github/workflows/ci.yml`, `integration_test/app_flow_test.dart`, `tools/check_environment.py`, `test/phase5_accessibility_test.dart` | Generated verification automation and responsive tests. Local configuration and widget checks passed. Device integration and hosted CI remain unverified. |
| `lib/core/location/location_providers.dart`, map and comparison screens | Assisted with location error feedback and an accessible back-button label. Automated tests passed. Physical GPS and screen-reader checks remain pending. |
| `README.md`, `ENVIRONMENTS.md`, `DEPLOYMENT.md`, `RELEASE.md`, `PRIVACY.md`, `AI_FEATURE.md`, `backend/API_CONTRACT.md`, `MILESTONE.md`, `USER_TEST.md`, `.gitignore` | Assisted with release documentation and local file exclusions. Deployment, user testing and final submission evidence remain outstanding. |

## Phase 6 assistance record

The following changes were drafted with Codex at level 3, draft and verify. Student review and any student-authored modifications remain for the team to record.

| Files | Change and verification |
|---|---|
| `test/phase6_repository_failures_test.dart` | Added repository failure tests. Analysis caught an unnecessary import, which was removed. Tests passed. |
| `test/phase6_location_test.dart` | Added permission and nearest-stop tests using a fake. Tests passed. |
| `test/phase6_journey_flow_test.dart` | Added seeded journey, compare, consent, fallback, save and removal widget flow. Focused test passed. |
| `test/phase6_screen_states_test.dart` | Added Home, Results, Compare and Saved loading, empty and error assertions. Tests passed. |
| `test/phase6_suggestion_edges_test.dart` | Added fare tie and unavailable-provider cases. Full coverage suite passed. |
| `integration_test/app_flow_test.dart` | Added browser journey and account persistence flow. A premature wait was corrected. Emulator-backed browser run passed. |
| `test_driver/integration_test.dart` | Added the Flutter browser integration driver. Browser run passed. |
| `firestore.rules` | Added saved-route field and type checks. The previous rule accepted incomplete owner writes. Emulator verification passed. |
| `firebase_tests/rules_test.py` | Added unmatched-path and invalid-write cases. All three emulator tests passed. |
| `QA_PHASE6.md` | Recorded rubric evidence and outstanding device, AI, production and release checks. |
| `RELEASE.md` | Added the observed Phase 6 test and coverage results. |
| `MILESTONE.md` | Added the Phase 6 verification summary without changing milestone tags. |
| `ACCESSIBILITY.md` | Recorded automated state and responsive checks and pending TalkBack. |
| `AI_FEATURE.md` | Recorded mocked fallback verification and pending live provider acceptance. |

## Phase 3 and 4 assistance record

Codex assistance level for these entries: **Level 3 — draft and verify**.
This means Codex drafted or changed code and tests, then used the recorded
automated checks; it does not mean the team has completed its own review.

| Files or change | AI contribution and observed verification/error |
|---|---|
| `lib/features/search/presentation/{home_screen.dart,stop_dropdown_entries.dart}`, `lib/features/routes/data/passenger_stations.dart`, `test/{station_dropdown_test.dart,passenger_stations_test.dart,journey_selection_test.dart}` | Assisted with stop-ID-safe passenger station grouping and dropdown selection persistence. Focused tests covered same-name stops and stored selections. |
| `lib/features/routes/data/{journey_stop_range.dart,gtfs_dataset.dart}`, `lib/features/routes/presentation/providers.dart`, `test/journey_stop_range_test.dart` and route-order tests | Assisted with forward-only matching and ordered journey segments. Existing tests expecting reverse matching were updated after the source-of-truth stop order was checked. |
| `lib/features/routes/data/{gtfs_database_importer.dart,gtfs_dataset.dart}`, `backend/app/{data.py,gtfs_data.py}`, `backend/tests/test_api.py`, `test/gtfs_repository_parity_test.dart` | Assisted with making the selected GTFS asset the shared route/stop source. Importer and API parity checks validate the existing dataset; fare records were kept separate. |
| `lib/features/routes/data/{legacy_gtfs_fares.dart,confirmed_route_fares.dart}`, `test/legacy_gtfs_fares_test.dart`, `test/confirmed_fare_integration_test.dart` | Assisted with exact endpoint/type fare mapping and focused lookup tests. Unmatched route fares remain unknown; no amount was generated. |
| `lib/features/map/presentation/{route_geographic_map.dart,route_map_geometry.dart,map_providers.dart}`, `lib/features/routes/data/database/route_shape_points_table.dart`, map tests | Assisted with reading ordered GTFS shapes and displaying incomplete-geometry notices. Automated tests cover geometry selection and map content; physical GPS remains unverified. |
| `lib/features/search/presentation/{home_screen.dart,search_providers.dart}`, preference repository code and journey-selection tests | Assisted with synchronizing origin/destination state and preserving last-search restoration. Tests cover rebuild and restored selection behavior. |
| `AI_FEATURE.md`, `backend/app/{hosted_ai.py,config.py,ai_limits.py}`, hosted AI providers and tests | Assisted with the consent-based OpenAI Responses integration, strict candidate validation, request limits and local fallback. Mocked failure tests passed. The recorded live provider request returned `429 provider_rate_limited`, so live hosted acceptance remains pending. |

## Phase 7 documentation record

Codex assistance level: **Level 3 — draft and verify**. Changes in this phase
were documentation and presentation materials only; no product implementation
was changed for Phase 7.

| Files | Contribution and validation |
|---|---|
| `README.md`, `MILESTONE.md`, `DECISIONS.md`, `PRIVACY.md`, `USER_TEST.md`, `RELEASE.md`, `QA_PHASE6.md`, `FINAL_SUBMISSION_CHECKLIST.md`, `PRESENTATION.md`, `presentation/Bus_Route_Helper_Final_Presentation.pptx`, `integration_test/app_flow_test.dart`, `test/route_details_screen_test.dart` | Prepared setup/evidence docs, updated the route-details map-button integration/widget coverage, and made an editable eight-slide deck with labelled screenshot placeholders. Latest verification passed 217 Flutter tests (60.28% coverage), analyzer, formatting, 37 backend tests and 3 Firebase rules tests using JDK 25. Both debug flavors built. Browser integration cannot target web in this Flutter version; Android device/AVD is unavailable. |

Phase 7 also updated `integration_test/app_flow_test.dart` and
`test/route_details_screen_test.dart` to exercise the actual “View on map”
button. The focused route-details tests passed; the full Flutter suite passed
217 tests. The Firebase rules tests passed with JDK 25. The browser-target
integration command was attempted and reported that web devices are not
supported for integration tests; the Android emulator/CI run remains pending.

## Verified errors and corrections

- In Phase 5, analysis caught a missing `appFlavor` import in the environment
  selection change. The import was added and environment tests/analyzer passed.
- In Phase 6, an initial integration-test wait did not allow the route flow to
  settle. The wait was corrected and the browser integration run passed. Phase
  7 replaced the direct map navigation with a tap on “View on map” and added a
  focused widget regression. Emulator-backed browser execution still requires
  Java 25, unavailable on this machine.

The table records AI assistance and test results, not a substitute for each
student's review. Team members should replace or supplement these entries if
their actual authorship, review, or validation differs.
