# Deployment and release preparation

## Backend

From the repository root, create a Python 3.12 environment and install the locked dependencies.

    python -m venv backend/.venv
    .\backend\.venv\Scripts\python.exe -m pip install -r backend/requirements-lock.txt
    .\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 18000

On Unix use backend/.venv/bin/python. Verify /routes, /stops and /docs at http://127.0.0.1:18000. The repository includes the two required JSON assets under assets/data. If deploying only backend/, include both assets and set GTFS_DATA_PATH and FARE_DATA_PATH to their absolute paths.

The optional backend/.env is loaded without overriding process environment variables. It is ignored by Git. Set OPENAI_API_KEY and OPENAI_MODEL using a secret manager in deployed environments. Never place credentials in Flutter, source control or CI logs. See AI_FEATURE.md for the hosted AI contract and pending live acceptance.

A public deployment needs a managed HTTPS endpoint, trusted proxy and distributed rate limiting, restricted CORS for the actual web origin, monitoring and provider usage controls. The latest read-only check of `https://bus-route-helper.onrender.com` returned 16 routes and 52 stops. `GET /routes/anbessa_gtfs_10466290` returned the ordered 8-stop A24 segment and its confirmed ETB 20 fare; OpenAPI includes `/ai/suggestion`. Verify CORS using the actual deployed Flutter web origin and verify a live hosted-AI response separately before claiming full production acceptance.

The repository-root `render.yaml` describes the `bus-route-helper` FastAPI service. Render should build from the repository root so the service packages `backend/` and both authoritative JSON assets under `assets/data/`. During Blueprint setup, set `CORS_ALLOWED_ORIGINS` to the exact HTTPS origin of the deployed Flutter web app. Add `OPENAI_API_KEY` and `OPENAI_MODEL` in Render's secret/environment settings only when hosted AI access is available. Route/stop parity and the A24 detail were verified live; CORS for the actual web origin and live AI execution still need verification.

## Signing

Use an existing release keystore stored outside the repository. The ignored `android/key.properties` and `android/upload-keystore.jks` are local-only. The current workspace has the configured `upload-keystore.jks` path, `upload` alias, and populated password fields. A production APK was built locally and verified with `apksigner` using the v2 signature scheme and the expected package ID `com.example.bus_route_helper`. Neither signing values nor their hashes are needed in Git.

For future builds, use the production APK or AAB command in ENVIRONMENTS.md. Let Flutter refresh package/plugin metadata before release builds; using `--no-pub` after integration tests can leave a test-plugin registrant that breaks Android release compilation. Verify APK signatures with Android SDK `apksigner` or AAB signatures with `jarsigner`, and confirm the application ID. Do not paste passwords into commands or logs.

## Verification

Activate `backend/.venv` first so the backend tests and Firebase rules runner use the installed `httpx` dependency. In PowerShell run `& .\backend\.venv\Scripts\Activate.ps1`; on Unix use `source backend/.venv/bin/activate`.

Firebase CLI 16.0.1 requires JDK 25 or newer for the Cloud Firestore emulator.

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
