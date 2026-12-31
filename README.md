# Bus Route Helper

Bus Route Helper is a Flutter application that helps users find and compare Minibus and Anbessa bus routes, stops, and fares in Addis Ababa, Ethiopia.

The application provides route search, route comparison, saved routes, user authentication, and route suggestions.

The [final presentation deck](presentation/Bus_Route_Helper_Final_Presentation.pptx)
is an editable eight-slide PowerPoint. It contains labelled screenshot
placeholders pending genuine runtime captures.

The selected GTFS routes and stops are bundled in
`assets/data/addismap_selected_routes.json`. The 16 user-confirmed fares are
stored in `assets/data/confirmed_route_fares.json` and shared by Drift and
FastAPI. Each fare applies only to its recorded route and ordered stop pair.
Other journeys show an unavailable fare.

The route map uses supplied shape points and clips selected journeys when their
stops can be located on the shape. It keeps all route stop markers visible.
C17 starts about 365 m from its first shape vertex. Tx Gl 009 starts at
Kazanchis, about 2.233 km from the supplied shape start near 4 Kilo. These
routes show an incomplete-geometry notice. No missing road segments are drawn.
Shape array order follows travel direction for these corridors even though
their source sequence values descend. The map includes an available location
in its initial bounds.

Route suggestions use recorded fares. Optional hosted OpenAI suggestions run
through FastAPI after explicit consent. Local suggestions remain available
when consent is declined or the provider is unavailable. See [AI_FEATURE.md](AI_FEATURE.md)
for secure configuration and testing.

## Phase 3 status

The selected GTFS routes, passenger station grouping, confirmed fares, map geometry and saved journeys are implemented. The preceding full Flutter run passed 191 tests, analysis and the release web build. The user verified live Firebase saving, persistence, removal and account isolation. Physical Android GPS acceptance remains pending. See `MILESTONE.md` and `RELEASE.md` for the acceptance record.

The latest current-tree verification passed 221 Flutter tests with 60.33% line
coverage, `flutter analyze --fatal-infos`, 37 backend tests, and three
Firestore rules tests using JDK 25. A signed production APK was built locally
against the current HTTPS endpoint; its v2 signature and application ID were
verified. The live API returned 16 routes, 52 stops, a valid A24 detail and an
OpenAPI `/ai/suggestion` path. Android integration CI, actual-web-origin CORS,
physical-device checks, live hosted AI, genuine user sessions, saved screenshots,
and final-tag CI remain pending; see
[FINAL_SUBMISSION_CHECKLIST.md](FINAL_SUBMISSION_CHECKLIST.md).

## Technology Stack

- **Flutter and Dart** — cross-platform application development.
- **Riverpod** — application state management.
- **GoRouter** — navigation and routing.
- **Drift and SQLite** — local database persistence.
- **SharedPreferences** — user preference persistence.
- **Firebase Authentication** — user authentication.
- **Cloud Firestore** — saved-route cloud storage.
- **FastAPI** — REST backend.

## Requirements

- Flutter 3.47.7
- Dart 3.13.5
- Python 3.12
- Google Chrome for web development and testing
- Android device or emulator (optional)
- Firebase project configuration

## 1. Clone the Repository

```bash
git clone https://github.com/Wube2106/bus_route_helper.git
cd bus_route_helper
```

## 2. Development and production

Install Flutter 3.47.7, Python 3.12, Node.js 22 and JDK 25. Run `flutter pub get`. The development flavor uses Firebase emulators and the local FastAPI server. Start both services using [ENVIRONMENTS.md](ENVIRONMENTS.md) and [DEPLOYMENT.md](DEPLOYMENT.md).

    flutter run --flavor development -d <android-device-id>
    flutter run -d chrome --dart-define=APP_ENV=development
    flutter build apk --flavor development --release

Production uses the existing Firebase project and builds with `API_BASE_URL=https://bus-route-helper.onrender.com`. The live API now returns the app's 16 routes and 52 stops, an A24 detail with fare, and exposes the hosted-AI path. The actual web origin CORS policy and live AI response still need acceptance checks. A local signed production APK is available; its publication status is unchanged.

    flutter run --flavor production -d <android-device-id> --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter build appbundle --flavor production --release --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com

For web production use `--dart-define=APP_ENV=production` with the same API_BASE_URL. See [ENVIRONMENTS.md](ENVIRONMENTS.md) for emulator ports and USB device setup.

## 3. Backend and Firebase

From a clean clone, install Python 3.12 and Node.js 22 or later, then run the
commands below from the repository root. Firebase CLI 16.0.1 is used for the
local Auth and Firestore emulators. The development Firebase demo project
does not write to the production project.

```powershell
python -m venv backend/.venv
.\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements-lock.txt
npm install --global firebase-tools@16.0.1
firebase emulators:start --project demo-bus-route-helper --only auth,firestore
```

In a second terminal, start FastAPI:

```powershell
.\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 18000
```

The API docs are available at `http://127.0.0.1:18000/docs`. See
[ENVIRONMENTS.md](ENVIRONMENTS.md) for emulator ports and USB setup, and
[DEPLOYMENT.md](DEPLOYMENT.md) for backend packaging, CORS and production
configuration. `backend/.env` is optional, ignored by Git, and not required
for local route search. Never copy real provider credentials into the clone.

## 4. Architecture

The feature-first Flutter application uses Riverpod, GoRouter and Drift. Firebase handles authentication and saved journeys. FastAPI serves the selected GTFS data and optional consent-based hosted suggestions.

```mermaid
flowchart LR
  UI[Flutter screens] --> P[Riverpod providers]
  P --> D[Drift and SharedPreferences]
  P --> F[Firebase Auth and Firestore]
  P --> A[FastAPI]
  A --> G[GTFS and confirmed fares]
  A --> L[Hosted LLM with consent]
```

Features include journey search, route comparison, maps, saved routes and
optional hosted suggestions. Genuine runtime screenshots have not yet been
captured. Capture Home, results, details, comparison, map, saved routes and
AI-consent screens from a running app before submission; the proposed UI
sketches in `PROPOSAL.md` are not runtime evidence. See `PRESENTATION.md` for
the demonstration sequence.

## 5. Run Flutter Tests and Analysis

Run the Flutter test suite:

```bash
flutter test
```

Run tests with coverage generation:

```bash
flutter test --coverage
```

Run static analysis:

```bash
flutter analyze --fatal-infos
```

The Phase 6 acceptance run passed 216 Flutter tests and reported 60.28% line
coverage. That result is recorded in [QA_PHASE6.md](QA_PHASE6.md); rerun the
commands on the checkout being submitted to refresh evidence after changes.

The coverage report is generated at:

```text
coverage/lcov.info
```

## 6. Run Backend Tests

With the backend virtual environment activated, run:

```bash
python -m pytest backend/tests -v
```

On Windows with the virtual environment above:

```powershell
.\backend\.venv\Scripts\python.exe -m pytest backend/tests -q
firebase emulators:exec --project demo-bus-route-helper --only auth,firestore "python firebase_tests/rules_test.py"
```

Browser integration uses the command in `.github/workflows/ci.yml` and
requires Firebase emulators and Chrome. The Android integration job also
requires an Android emulator with hardware acceleration. Final-tag CI cannot
be verified until the team creates and pushes that tag.

## 7. Project Structure

```text
lib/
  core/
  features/
    auth/
    compare/
    map/
    routes/
    saved/
    search/
    preferences/

backend/
  app/
  tests/

test/
web/
```

The Flutter application follows a feature-oriented architecture. Features separate data, domain, and presentation responsibilities, while shared application infrastructure is organized under `core/`.

## 8. Project Documentation

The repository includes the following supporting documentation:

- `MILESTONE.md` — milestone objectives, implementation details, and verification results.
- `AI_USAGE.md` — disclosure of AI tools and assistance used during development.
- `ACCESSIBILITY.md` — accessibility checklist and review.
- `PRIVACY.md` — privacy and data-handling documentation.
- `RELEASE.md` — release-readiness checklist.
- `QA_PHASE6.md` — Phase 6 test evidence and limits.
- `PRESENTATION.md` — lecturer presentation outline and demonstration run sheet.
- `FINAL_SUBMISSION_CHECKLIST.md` — final rubric evidence and external actions.
- `backend/API_CONTRACT.md` — REST API contract.
