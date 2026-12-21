# Bus Route Helper REST API contract (proposal)

Base path: `/`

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
    {"routeId":"r1","name":"Mexico – Megenagna (Anbessa)","type":"anbessa","stopCount":4,"fareEtb":20},
    {"routeId":"r7","name":"Mexico – Megenagna (Minibus)","type":"minibus","stopCount":4,"fareEtb":30}
  ]
}
```

Preference values: `cheapest`, `fewestStops`, `none`.

Response matches the M1 Suggestion model:

```json
{"routeId":"r1","reason":"Mexico – Megenagna (Anbessa) has the lowest fare (ETB 20)."}
```

## Errors

Not found: HTTP 404, for example
`{"detail":{"code":"route_not_found","message":"The requested route was not found."}}`.

Invalid request: HTTP 422 with `detail.code = "validation_error"`,
`detail.message`, and an `errors` array.
