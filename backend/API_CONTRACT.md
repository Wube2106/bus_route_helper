# Bus Route Helper REST API contract (proposal)

Base path: `/`

## Dataset and deployment

The API loads `assets/data/addismap_selected_routes.json` from the repository
root at startup. Each of the eight corridors produces an Anbessa and a Minibus
route, with the same IDs, names and stop sequences as the Flutter importer.
The 57 source stop occurrences produce 114 route-stop entries after expansion.
The 16 user-confirmed fares are loaded from `confirmed_route_fares.json`.
Each fare applies to its exact ordered stop pair. Other pairs remain unknown.

Deploy from the repository root with the JSON asset included. If deploying
only `backend/`, package both JSON files and set `GTFS_DATA_PATH` and
`FARE_DATA_PATH` to their absolute paths before starting Uvicorn.
Startup fails if either file is missing.

Flutter uses its validated local Drift database for active journey data.
The REST repository remains available through `restRouteRepositoryProvider`.
Its base URL is `API_BASE_URL` at build time, defaulting to
`http://127.0.0.1:18000`. No automatic remote deployment is configured here.

## GET /routes

Returns `{ "items": [...] }`. Each item contains `id`, `name`, `type`
(`anbessa` or `minibus`), and `stopIds` in travel order.

## GET /routes/{id}

Returns `id`, `name`, `type`, `stops`, and `fares`. Each stop contains
`id`, `name`, `latitude`, `longitude`, `isPopular`, and `position`.
Each fare contains `routeId`, `fromStopId`, `toStopId`, `amountEtb`, and
`checkedOn` (`YYYY-MM-DD`). Stops are in route order.

## GET /stops?query=

Returns `{ "items": [...] }` using the Stop fields. Search is
case-insensitive. An omitted or blank query returns all stops, matching
the existing M1 repository behavior.

## POST /suggestion

Request:

```json
{
  "fromName": "Mexico Station",
  "toName": "Megenagna",
  "preference": "cheapest",
  "options": [
    {"routeId":"anbessa_gtfs_10466290","name":"Mexico – Megenagna (Anbessa)","type":"anbessa","stopCount":8,"fareEtb":20},
    {"routeId":"minibus_gtfs_10466290","name":"Mexico – Megenagna (Minibus)","type":"minibus","stopCount":8,"fareEtb":40}
  ]
}
```

Preference values: `cheapest`, `fewestStops`, `none`.

Response matches the M1 Suggestion model:

```json
{"routeId":"anbessa_gtfs_10466290","reason":"Mexico – Megenagna (Anbessa) has the lowest fare (ETB 20)."}
```

## Errors

Not found: HTTP 404, for example
`{"detail":{"code":"route_not_found","message":"The requested route was not found."}}`.

Invalid request: HTTP 422 with `detail.code = "validation_error"`,
`detail.message`, and an `errors` array.

## POST /ai/suggestion

The optional hosted endpoint requires explicit consent and accepts only
`fromStopId`, `toStopId`, `routeIds`, `preference` and `consent: true`.
Candidate IDs must serve the ordered journey. Fares are loaded from the
confirmed dataset. The response contains `routeId`, `reason` and
`source: hosted`. Invalid input, provider failures and rate limits return
structured errors. See [AI_FEATURE.md](../AI_FEATURE.md) for the complete
contract, environment variables and local setup. The existing
`/suggestion` endpoint remains deterministic.

## Environment and CORS

Set APP_ENVIRONMENT=production for deployed services. CORS_ALLOWED_ORIGINS accepts explicit comma-separated HTTPS origins. Development allows localhost origins. The backend loads the optional ignored backend/.env without overriding process variables. See DEPLOYMENT.md for setup.
