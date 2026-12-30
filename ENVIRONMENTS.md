# Application environments

| Setting | development | production |
|---|---|---|
| Android application ID | com.example.bus_route_helper.development | com.example.bus_route_helper |
| Firebase | demo-bus-route-helper, local emulators | existing bus-route-helper Firebase project |
| REST | local HTTP, port 18000 by default | `https://bus-route-helper.onrender.com` supplied; live deployment is stale (12 routes, 18 stops) and missing `/ai/suggestion` |
| Authentication | emulator port 19099 | Firebase Authentication |
| Firestore | emulator port 18080 | Cloud Firestore |

Android selects the environment with --flavor development or --flavor production. Web uses --dart-define=APP_ENV=development or production. An unflavoured build defaults to development. Conflicting selections fail at startup. Production requires API_BASE_URL and rejects local addresses. Development accepts local HTTP addresses only.

The Android emulator uses 10.0.2.2 to reach the host. Chrome uses 127.0.0.1. Set EMULATOR_HOST for a different local address. For a USB Android device, run adb reverse for ports 19099, 18080 and 18000, then use --dart-define=EMULATOR_HOST=127.0.0.1.

## Local services

Install Node.js 22 or later, JDK 25 or later and Firebase CLI 16.0.1. From the repository root run

    npm install --global firebase-tools@16.0.1
    firebase emulators:start --project demo-bus-route-helper --only auth,firestore

The demo project avoids production access. Firestore loads firestore.rules. Auth and Firestore data are temporary unless the emulator export options are used.

In another terminal start FastAPI as described in DEPLOYMENT.md. Run

    flutter run --flavor development -d <android-device-id>
    flutter run -d chrome --dart-define=APP_ENV=development

## Production

The supplied HTTPS base URL is `https://bus-route-helper.onrender.com`, but its current route/stop counts and OpenAPI paths do not match this app. Do not use it for a production release until the Render owner deploys the current backend and selected GTFS/fare assets and verifies the 16-route/52-stop parity.

    flutter run --flavor production -d <android-device-id> --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter build apk --release --flavor production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter build appbundle --release --flavor production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com
    flutter run -d chrome --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://bus-route-helper.onrender.com

Replace placeholders with the deployed URL. Configure signing as described in DEPLOYMENT.md before making the release artifact. Production uses the existing Firebase options and does not connect to emulators.
