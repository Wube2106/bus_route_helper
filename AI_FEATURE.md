# Hosted AI route suggestions

## Architecture

Compare Routes retains its local deterministic suggestion. Hosted AI is optional and requires an explicit consent choice. Flutter sends the selected stop IDs, candidate route IDs and preference to FastAPI. No Firebase token, email, password or provider key is included.

The backend validates each candidate against the GTFS stop sequence, including the reviewed Mexico and Megenagna station groups. It looks up exact route/stop-pair fares from the confirmed fare asset. A small reviewed station-group mapping in hosted_ai.py mirrors passenger_stations.dart and must be kept in sync when groups change.

OpenAIProvider calls the OpenAI Responses API with a strict JSON schema. The model selects a route and a rationale category. The backend validates both against the candidates and preference, then constructs the displayed explanation from authoritative data. Unknown fares remain unknown. The RecommendationProvider protocol and dependency allow another hosted provider to be substituted.

Official references
- https://developers.openai.com/api/docs/guides/structured-outputs
- https://developers.openai.com/api/reference/resources/responses/methods/create

## Configuration

Set these environment variables in the backend process using your secret manager or a secure local environment. Never put credentials in Dart, web assets, source control, command history or a committed file.

| Variable | Purpose |
|---|---|
| OPENAI_API_KEY | Backend-only OpenAI API key |
| OPENAI_MODEL | Model ID with Responses API structured-output support and access in your project |
| GTFS_DATA_PATH | Optional absolute path to the GTFS JSON |
| FARE_DATA_PATH | Optional absolute path to the confirmed fares JSON |

Both OpenAI variables are required for hosted requests. Without them the endpoint returns an unavailable response and Flutter offers a local suggestion. Configure API billing and usage limits with the provider before live use.

## Local run

From the repository root, install backend dependencies in the virtual environment described in README.md. Set the environment variables in the backend terminal, then run

    .\backend\.venv\Scripts\python.exe -m uvicorn app.main:app --app-dir backend --host 127.0.0.1 --port 18000
    flutter run -d chrome --web-port 5000 --dart-define=API_BASE_URL=http://127.0.0.1:18000

For Android use a reachable backend address in API_BASE_URL. The backend must be bound to an appropriate interface for local device testing. Keep it on a trusted network. Production hosting and distributed abuse controls require a separate deployment review.

In Compare Routes select two valid options, open Hosted AI options and choose Allow and request. Use local only revokes the stored preference and requests a local suggestion. Cancel sends nothing. Ordinary searches and comparison remain available without consent.

## API

POST /ai/suggestion accepts application/json

    {
      "fromStopId": "node/7080440208",
      "toStopId": "node/7080440203",
      "routeIds": ["anbessa_gtfs_10466290", "minibus_gtfs_15912956"],
      "preference": "cheapest",
      "consent": true
    }

Preference is cheapest, fewestStops or none. Supply one to four distinct valid candidate route IDs. Consent must be true. Additional fields are rejected.

A successful response contains routeId, reason and source set to hosted. The explanation is built from validated records. Invalid journeys and missing recorded fares for a cheapest request return 422. Invalid model output returns 502, provider unavailability returns 503, timeouts return 504, excessive requests return 429 and bodies above 8 KiB return 413. Errors contain a safe detail code and message.

## Reliability and privacy

The HTTP client has a 5-second connect timeout and 15-second request-phase timeout. The endpoint also limits the provider operation to 20 seconds. The client has a 25-second timeout. A per-client in-memory limiter allows 10 requests per minute per backend process. It is not distributed and depends on the observed client address. Configure trusted proxies and shared limits before public deployment.

The provider receives route names, types, endpoint names, stop counts, known fares and the preference. The request sets store to false. Provider retention and processing remain subject to the applicable OpenAI service terms and account settings. Application logs record only failure categories.

On network errors, invalid responses or provider failures, Flutter shows a clearly labelled local suggestion when one can be calculated. Missing fares are never estimated.

## Verification

Run

    .\backend\.venv\Scripts\python.exe -m pytest backend/tests
    flutter test --timeout 120s
    flutter analyze --fatal-infos --no-pub
    flutter build web --release --no-pub --no-wasm-dry-run

Automated tests use mocked provider responses and HTTP transports. For live acceptance, configure an authorized OpenAI project, run the backend and app, opt in, request a suggestion for Mexico to Megenagna, and verify the hosted label and recorded fares. Disable provider access and repeat to check the local fallback. Do not share the key or request logs.

## Environment loading

The backend loads the optional ignored backend/.env at startup without overriding existing process variables. For production use a secret manager and set APP_ENVIRONMENT=production. Configure CORS_ALLOWED_ORIGINS with actual HTTPS web origins as described in DEPLOYMENT.md. Live provider acceptance remains pending.

Phase 6 retained the reported live `429 provider_rate_limited` outcome. Automated provider and client tests verified failure handling and local fallback without making paid requests. A successful live hosted response remains unverified.
