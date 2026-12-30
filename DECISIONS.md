# Project decisions

## Use the selected GTFS asset as the route source of truth

**Decision:** Load route and stop records from `assets/data/addismap_selected_routes.json`, and retain each GTFS stop ID and ordered route-stop entry. Passenger-facing station groups are a separate presentation layer.

**Context and reason:** Several stops share names or sit near one another. Name-only merging would lose identity or route connectivity. The importer preserves the 52 unique stop IDs, 16 routes and 57 route-stop entries while grouping the 50 passenger choices for display.

**Alternative considered:** Hand-maintain a second backend route list or merge stops by name. Both can drift from GTFS identity and order, so they were rejected.

**Consequence:** Flutter and FastAPI load the same checked-in asset. Route matching and journey segments use ordered stop sequences; displayed station groups keep the original selectable stop IDs.

## Separate confirmed route facts from hosted AI selection

**Decision:** Keep stop IDs, candidate routes and confirmed fares in application/backend data. After explicit consent, the hosted model can select among validated candidates; FastAPI validates the response and constructs the displayed reason.

**Context and reason:** A generative model must not invent an ETB amount or cause an unconfirmed route to be presented as valid.

**Alternative considered:** Ask the model to create a complete route and fare response. This would make factual correctness difficult to guarantee.

**Consequence:** Local suggestions remain available when consent is declined or the provider fails. Hosted acceptance is still pending because the prior live request received HTTP 429 `provider_rate_limited`.

## Isolate development and production services

**Decision:** Development uses a dedicated Android application ID, Firebase emulators and a local REST server. Production uses the production Firebase configuration and requires an explicit HTTPS `API_BASE_URL`.

**Context and reason:** Local testing must not write to production Firebase, and production clients must not silently call localhost.

**Alternative considered:** Reuse one configuration for both environments. It risks test data reaching production and makes an unavailable backend look like a valid release configuration.

**Consequence:** Development and production debug builds were verified in Phase 5. The real production URL has not been supplied, so a production-connected build is not yet verified.

## Keep signing material outside Git

**Decision:** Gradle reads optional local release signing properties. The example file contains placeholders; the real properties file and keystore stay outside Git.

**Context and reason:** Android signing keys are private release credentials.

**Alternative considered:** Commit a keystore or fall back to the debug key. Both make the release identity unsafe or invalid for production distribution.

**Consequence:** Without user-provided release credentials, production release output remains unsigned and is not a distributable signed artifact.
