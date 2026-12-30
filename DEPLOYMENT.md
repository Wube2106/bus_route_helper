# Deployment and release preparation

## Backend

From the repository root, create a Python 3.12 environment and install the locked dependencies.

    python -m venv backend/.venv
    .\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements-lock.txt
    .\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 18000

On Unix use backend/.venv/bin/python. Verify /routes, /stops and /docs at http://127.0.0.1:18000. The repository includes the two required JSON assets under assets/data. If deploying only backend/, include both assets and set GTFS_DATA_PATH and FARE_DATA_PATH to their absolute paths.

The optional backend/.env is loaded without overriding process environment variables. It is ignored by Git. Set OPENAI_API_KEY and OPENAI_MODEL using a secret manager in deployed environments. Never place credentials in Flutter, source control or CI logs. See AI_FEATURE.md for the hosted AI contract and pending live acceptance.

A public deployment needs a managed HTTPS endpoint, trusted proxy and distributed rate limiting, restricted CORS for the actual web origin, monitoring and provider usage controls. The supplied endpoint `https://bus-route-helper.onrender.com` responds over HTTPS, but the live deployment is not release-ready: GET `/routes` returns 12 entries and GET `/stops` returns 18, while this project requires 16 routes and 52 stops; `anbessa_gtfs_10466290` returns 404. Its OpenAPI document exposes `/suggestion` but not `/ai/suggestion`, which the hosted Flutter client calls. The Render owner must deploy the current backend and GTFS/fare assets, set production environment variables and provider secrets in the host's secret manager, and configure CORS for the actual web origin before production connectivity can be accepted.

The repository-root `render.yaml` now describes the FastAPI web service. Render should build from the repository root so the service packages `backend/` and both authoritative JSON assets under `assets/data/`. During Blueprint setup, set `CORS_ALLOWED_ORIGINS` to the exact HTTPS origin of the deployed Flutter web app. Add `OPENAI_API_KEY` and `OPENAI_MODEL` in Render's secret/environment settings only when hosted AI access is available. After deployment, verify `/routes` (16 entries), `/stops` (52 entries), a GTFS route detail, `/ai/suggestion`, and the browser CORS preflight from the actual app origin. The manifest prepares deployment; it does not update the existing Render service until the owner applies it and deploys.

## Signing

Use an existing release keystore stored outside the repository. Copy android/key.properties.example to android/key.properties locally and replace every placeholder. The storeFile path may be absolute or relative to android/. Restrict file access and keep the keystore and passwords out of Git. The real properties file and keystore extensions are ignored. In the current workspace `android/upload-keystore.jks` exists, and the ignored properties file now has `storeFile=upload-keystore.jks` and `keyAlias=upload`. Its two password entries remain blank, so Gradle does not configure production signing and no signed release was built. Fill those values locally; do not send or commit them.

Without these properties, production release output is unsigned. Do not distribute it as a signed release. With the properties configured, build the production APK or AAB using the command in ENVIRONMENTS.md. Verify the signer with Android SDK apksigner for APKs or jarsigner for AABs and confirm the application ID. Do not paste passwords into commands or logs.

## Verification

    flutter pub get --enforce-lockfile
    dart format --output=none --set-exit-if-changed lib test integration_test
    flutter analyze --fatal-infos --no-pub
    flutter test --no-pub --timeout 120s
    python -m pytest backend/tests
    firebase emulators:exec --project demo-bus-route-helper --only auth,firestore "python firebase_tests/rules_test.py"
    python tools/check_environment.py

The device integration test requires a running Android emulator and the Firebase emulators. Run it through the CI command in .github/workflows/ci.yml. The workflow checks final-tag pushes when the tag is eventually created by the group. Its result on that tag remains pending.

## Release gates

Confirm the real HTTPS endpoint and production Firebase settings, sign and verify the production build, and retain the artifact for the final tag. The group must complete user testing, screenshots, presentation materials, final rubric self-scoring and coverage measurement. Final tagging and submission are outside this preparation step.

## Production HTTP settings

Set APP_ENVIRONMENT=production on the backend. For a web deployment, set CORS_ALLOWED_ORIGINS to a comma-separated list of the actual HTTPS application origins, without paths or wildcards. With no origins configured, browser cross-origin requests are denied. Native clients do not use CORS. Development permits localhost origins only.
