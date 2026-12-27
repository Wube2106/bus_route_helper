# Bus Route Helper

Bus Route Helper is a Flutter application that helps users find and compare Minibus and Anbessa bus routes, stops, and fares in Addis Ababa, Ethiopia.

The application provides route search, route comparison, saved routes, user authentication, and route suggestions.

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
- Python 3.10 or later
- Google Chrome for web development and testing
- Android device or emulator (optional)
- Firebase project configuration

## 1. Clone the Repository

```bash
git clone https://github.com/Wube2106/bus_route_helper.git
cd bus_route_helper
```

## 2. Set Up the Flutter Application

Check the Flutter installation and install dependencies:

```bash
flutter --version
flutter doctor
flutter pub get
```

### Run on Chrome

```bash
flutter run -d chrome --web-port 5000 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

### Run on Android

For a physical Android device, start the backend with:

```powershell
python -m uvicorn app.main:app --app-dir backend --host 0.0.0.0 --port 8000
```

Then run the Flutter app with your computer LAN IP replacing YOUR_COMPUTER_LAN_IP:

```bash
flutter run --dart-define=API_BASE_URL=http://YOUR_COMPUTER_LAN_IP:8000
```

Keep the phone and computer on the same network and allow the connection through the computer firewall.

### Local Database

The application uses Drift with SQLite for local persistence. During application startup, the database is initialized and seeded with the project's sample route data when the database is empty.

For web execution, the required SQLite WebAssembly and Drift worker assets are located in the `web/` directory.

## 3. Firebase Configuration

The repository includes Firebase configuration files:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`
- `firestore.rules`

The configured Firebase project is `bus-route-helper`.

Before using authentication and saved routes:

1. Enable Email/Password authentication in Firebase Authentication.
2. Create a Cloud Firestore database.
3. Review and deploy the security rules in `firestore.rules`.
4. Verify that the Firebase configuration matches the project environment.

Do not commit private server credentials or service-account keys.

## 4. Run the FastAPI REST Backend

The FastAPI backend is a separate service consumed by the Flutter application through an HTTP data source and repository abstraction. The route repository tries REST first and falls back to local Drift data when a connection failure prevents the REST service from being reached.

From the repository root, create a Python virtual environment:

```powershell
python -m venv backend/.venv
```

Activate it on Windows PowerShell:

```powershell
.\backend\.venv\Scripts\Activate.ps1
```

On macOS or Linux:

```bash
source backend/.venv/bin/activate
```

Install the backend dependencies:

```bash
pip install -r backend/requirements.txt
```

Start the API from the repository root:

```bash
python -m uvicorn app.main:app --app-dir backend --reload
```

The backend is available at:

- **API base URL:** `http://127.0.0.1:8000`
- **Interactive API documentation:** `http://127.0.0.1:8000/docs`

### REST API Endpoints

| Method | Endpoint | Description |
|---|---|---|
| GET | `/routes` | List available routes |
| GET | `/routes/{route_id}` | Retrieve route details, stops, and fares |
| GET | `/stops?query=` | Search for stops |
| POST | `/suggestion` | Request a route suggestion |

**Integration status:** REST integration is implemented in the Flutter application using the HTTP client, REST data source, repository, and local Drift fallback.

**Suggestion behavior:** The `/suggestion` endpoint uses a deterministic, preference-based algorithm; it is not a generative AI service.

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

The coverage report is generated at:

```text
coverage/lcov.info
```

## 6. Run Backend Tests

With the backend virtual environment activated, run:

```bash
python -m pytest backend/tests -v
```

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
- `backend/API_CONTRACT.md` — REST API contract.
