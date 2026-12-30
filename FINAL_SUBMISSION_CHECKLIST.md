# Final submission checklist

This checklist is the Phase 7 evidence map for the final course rubric. It
separates repository evidence from checks that need a real endpoint, account,
device, participant or final GitHub tag. “Phase 6 pass” refers to recorded
prior evidence in `QA_PHASE6.md`, not a new Phase 7 run.

| Requirement | Evidence | Result | Remaining action |
|---|---|---|---|
| Functionality: main stories, empty/error states | Flutter feature tests and browser journey/account flow in `QA_PHASE6.md` | Phase 7 clean working-tree copy: 217 Flutter tests passed | Complete genuine user sessions in `USER_TEST.md`; browser Firebase integration remains blocked by local Java version. |
| Architecture: feature structure, providers, immutable models, repositories | `lib/core/`, `lib/features/`, analyzer and tests | Implemented; final `flutter analyze --fatal-infos` passed with no issues (57.9 seconds). |
| Data/backend: Drift, REST, Firebase Auth/Firestore, rules | repository tests, backend tests, `firebase_tests/`, `firestore.rules` | Local API contract: 16 routes, 52 stops, route detail/fare, and `/ai/suggestion` fake-provider response passed. Live endpoint is stale (12 routes/18 stops), selected route detail 404, no `/ai/suggestion`. Backend tests: 37 passed. | Render owner must deploy the current backend and assets. |
| Testing: coverage ≥60%, integration and CI | `QA_PHASE6.md`, `.github/workflows/ci.yml` | Current tree: 217 Flutter tests; 2,204 / 3,656 lines (60.28%); analyzer passed; backend 37 passed; Firebase rules 3 passed on JDK 25. | Final-tag CI remains pending. Flutter reports web integration unsupported; Android emulator/CI integration needs an emulator runner. |
| Route-details to map navigation | `test/route_details_screen_test.dart`, `integration_test/app_flow_test.dart` | Focused widget test taps the actual “View on map” button and verifies selected route; 8 route-details tests passed. | Full integration test needs the Android emulator/CI target; no device or AVD is attached. |
| Device feature: location permissions and failures | `lib/core/location/`, `test/phase6_location_test.dart`, `QA_PHASE6.md` | Automated fake-service cases passed | Connect a physical Android device to verify GPS, permission transitions and recovery. |
| AI: consent, disclosure, validation and fallback | `AI_FEATURE.md`, hosted provider tests, `QA_PHASE6.md` | Mocked tests and local `/ai/suggestion` response contract passed using a fake provider | Live hosted acceptance pending: no local key was available and the deployed API lacks `/ai/suggestion`. |
| Accessibility and UX | `ACCESSIBILITY.md`, responsive/text-scaling widget tests | 360/900px and 200% text-scaling checks passed | Verify TalkBack and real Android touch/readability behavior on a device. |
| Documentation: README, decisions, AI use | `README.md`, `DECISIONS.md`, `AI_USAGE.md`, `PRIVACY.md` | Present and reviewed in Phase 7 | Capture genuine screenshots and have the group confirm AI authorship and rubric scoring. |
| Process: member PRs/reviews for each milestone | Historical PR tables in `MILESTONE.md` | M1/M2 history recorded; final milestone evidence not confirmed | Group verifies GitHub PR authors/reviewers and fills the official self-score before final submission. |
| Release: flavors, IDs, signing, app assets, privacy | `android/app/build.gradle.kts`, `ENVIRONMENTS.md`, `DEPLOYMENT.md`, `PRIVACY.md` | Development and production debug APKs built. App IDs verified as `com.example.bus_route_helper.development` and `com.example.bus_route_helper`. Keystore ignored; path and alias set locally, password entries blank. | Render owner must deploy current API. Enter signing passwords locally, then build and verify signed production AAB/APK. |
| User testing | `USER_TEST.md` | Pending; no genuine session data supplied | Run and record real participant tasks, two observed problems, responses and follow-up results. |
| Presentation | `PRESENTATION.md` and slide deck, when generated | Talk track prepared; runtime images not available | Capture actual screens if desired, rehearse, and assign speaking sections to all members. |
| Clean-copy acceptance | README and `tools/check_environment.py` | Isolated copy of the current working tree verified; secrets, `.git`, build outputs and caches excluded | This was not a Git clone and does not verify a fresh GitHub checkout. |
| Phase 7 local test refresh | Flutter, backend and whitespace checks | Flutter 217 passed, 60.28% coverage; analyzer passed; backend 37 passed; Firebase rules 3 passed on JDK 25; dev/prod debug APKs built; `git diff --check` passed | Android integration, physical device, signed release, screenshots and genuine user testing remain pending. |
| Presentation artifact | `presentation/Bus_Route_Helper_Final_Presentation.pptx` | Editable 8-slide PPTX generated and package/layout/font validation passed; screenshot areas are labelled placeholders | Capture genuine runtime screenshots and assign group speaking sections. |

## Fresh checkout verification commands

Use Flutter 3.47.7 and do not copy `.env`, signing properties, keystores or
provider credentials into the checkout.

```powershell
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze --fatal-infos --no-pub
flutter test --coverage --no-pub --timeout 120s
python -m pytest backend/tests -q
firebase emulators:exec --project demo-bus-route-helper --only auth,firestore "python firebase_tests/rules_test.py"
python tools/check_environment.py
git diff --check
```

Phase 7 verification used Flutter 3.47.7 / Dart 3.13.5 and locked dependencies
in an isolated working-tree copy. `dart format --output=none
--set-exit-if-changed .`, `flutter analyze --fatal-infos --no-pub`, and the
full coverage suite passed. Backend dependencies were installed into a
separate temporary Python 3.12 environment; all 37 tests passed. The Firebase
CLI 16.0.1 requires Java 25, while this machine has Java 21, so emulator rules
and browser integration were not rerun.

The browser integration and Android emulator commands are in
`.github/workflows/ci.yml`. Do not claim final-tag CI until GitHub reports a
successful run for the user-created `final` tag.

## External actions required

1. Ask the Render owner to deploy the current FastAPI revision with the
   selected GTFS and confirmed fare JSON assets. Verify 16 routes, 52 stops,
   a selected GTFS route detail, `/ai/suggestion`, restricted CORS for the
   real web origin, production environment variables and secret-manager
   configuration. The current deployment at `https://bus-route-helper.onrender.com`
   serves a different dataset and cannot be accepted.
2. Fill the blank `storePassword` and `keyPassword` entries in ignored local
   `android/key.properties` using a secure local prompt. The configured
   keystore path and alias are `upload-keystore.jks` and `upload`. Never add
   either file to Git. Build a production AAB and, if needed, APK.
   Verify application ID, version, signature and file size with Android SDK
   tools.
3. Connect an Android device for location permission, GPS recovery and
   TalkBack checks. Record actual results in the QA documentation.
4. Run genuine participant tests and fill `USER_TEST.md`; capture real app
   screenshots for the README and presentation. The supplied PPTX currently
   contains labelled placeholders, not fabricated captures.
5. Have every group member check the PR history, rubric evidence and own
   understanding, then enter the official self-score in `MILESTONE.md`.
6. Review the complete diff; commit and push to `main`; create and push the
   final tag; verify CI on that tag; publish the GitHub release and attach the
   verified signed production artifact.

## Exact manual steps for unavailable external checks

### Firebase emulators and browser integration

JDK 25 is installed in this workspace and the three Firebase rules tests pass.
After connecting an Android device or AVD, set `JAVA_HOME` to JDK 25 and put
`%JAVA_HOME%\bin` first on `PATH`. From the repository root, run:

```powershell
npx --yes --package firebase-tools@16.0.1 firebase emulators:exec --project demo-bus-route-helper --only auth,firestore "python firebase_tests/rules_test.py"
npx --yes --package firebase-tools@16.0.1 firebase emulators:exec --project demo-bus-route-helper --only auth,firestore "flutter test integration_test/app_flow_test.dart --flavor development -d <android-emulator-id> --no-pub"
```

The equivalent Android emulator job is already configured in
`.github/workflows/ci.yml` with Java 25, Android API 35 and the final tag
trigger `final`. This machine has no connected device or configured AVD.

### Android signing and release verification

Use an existing team release keystore if one is available. Otherwise, have the
team agree on a new permanent release identity before generating a keystore;
Android updates require the same signing key. Keep the file outside the repo.
In PowerShell, `keytool` prompts for passwords interactively:

```powershell
$keystore = Join-Path $env:USERPROFILE 'Documents\bus-route-helper-release.jks'
keytool -genkeypair -v -keystore $keystore -alias bus-route-helper -keyalg RSA -keysize 2048 -validity 10000
Copy-Item android/key.properties.example android/key.properties
```

Edit the ignored local `android/key.properties` with the keystore path, alias
and passwords. Do not put passwords in shell arguments or source control. Once
the real HTTPS API URL is supplied, build:

```powershell
flutter build appbundle --release --flavor production --dart-define=API_BASE_URL=https://<real-api-host>
flutter build apk --release --flavor production --dart-define=API_BASE_URL=https://<real-api-host>
```

Verify the APK with `apksigner verify --print-certs
build/app/outputs/flutter-apk/app-production-release.apk`; use
`jarsigner -verify -verbose -certs` for the AAB. Check package ID
`com.example.bus_route_helper`, version and output size before distribution.

### Physical device, participant testing and screenshots

Install the development build on an Android device and run the three actual
tasks in `USER_TEST.md` without coaching. Observe location permission allow,
deny, permanently deny, GPS disabled and recovery; verify the location marker
and camera; navigate the app with TalkBack. Record only observed outcomes and
two real usability problems. For screenshots, run the app from the README's
development command, navigate to Home, results, details, comparison, map,
saved routes and AI consent, then use Windows Snipping Tool or Android
screenshots. Save genuine captures under a documented screenshots folder and
replace the labelled placeholders in the presentation; never use mockups as
runtime evidence.

The final GitHub actions above are for the user. No commit, push, tag or
release has been created by this preparation.
