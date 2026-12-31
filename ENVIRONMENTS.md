# Application environments

| Setting | development | production |
|---|---|---|
| Android application ID | com.example.bus_route_helper.development | com.example.bus_route_helper |
| Firebase | demo-bus-route-helper, local emulators | existing bus-route-helper Firebase project |
| REST | local HTTP, port 18000 by default | `https://bus-route-helper.onrender.com`; latest live check returned 16 routes, 52 stops, A24 detail/fare and `/ai/suggestion` in OpenAPI |
| Authentication | emulator port 19099 | Firebase Authentication |
| Firestore | emulator port 18080 | Cloud Firestore |

Android selects the environment with --flavor development or --flavor production. Web uses --dart-define=APP_ENV=development or production. An unflavoured build defaults to development. Conflicting selections fail at startup. Production requires API_BASE_URL and rejects local addresses. Development accepts local HTTP addresses only.

The Android emulator uses 10.0.2.2 to reach the host. Chrome uses 127.0.0.1. Set EMULATOR_HOST for a different local address. For a USB Android device, run adb reverse for ports 19099, 18080 and 18000, then use --dart-define=EMULATOR_HOST=127.0.0.1.

## Local services

Install Node.js 22 or later, JDK 25 or later (required by the Cloud Firestore emulator in Firebase CLI 16.0.1), and Firebase CLI 16.0.1. From the repository root run

    npm install --global firebase-tools@16.0.1

Then start the local API, Auth and Firestore emulators, and Chrome app with one command:

    .\tools\run_development.ps1

The launcher checks ports before starting services. It reuses healthy emulators and API services, refuses to take over a port occupied by an unrelated or incomplete service, and only stops process trees that it started when Flutter exits. Service logs are written under `%TEMP%\bus-route-helper-dev`. Use `-Device <device-id>` to run on a different Flutter target. For an Android emulator, use `-Device emulator-5554`; for a USB device, also configure the port reversals described above and set the matching `EMULATOR_HOST` before launching.

The demo project avoids production access. Firestore loads `firestore.rules`. Auth and Firestore data are temporary unless the emulator export options are used. The local launcher verifies that the API returns 16 routes and 52 stops before starting Flutter.

For manual startup instead of the launcher, start Firebase and FastAPI separately as described in DEPLOYMENT.md, then run

    flutter run --flavor development -d <android-device-id>
    flutter run -d chrome --dart-define=APP_ENV=development

## Production

The supplied HTTPS base URL is `https://bus-route-helper.onrender.com`. The latest live check confirmed route/stop parity, A24 detail/fare and the `/ai/suggestion` path. The production APK uses this URL. Verify CORS for the actual web origin and a live hosted-AI response separately.

    flutter run --flavor production -d <android-device-id> --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter build apk --release --flavor production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter build appbundle --release --flavor production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter run -d chrome --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com

Replace placeholders with the deployed URL. Configure signing as described in DEPLOYMENT.md before making the release artifact. Production uses the existing Firebase options and does not connect to emulators.
