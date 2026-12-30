# Privacy Policy and Data Safety — Bus Route Helper

**Last reviewed:** 30 December 2026

## 1. Introduction

Bus Route Helper is a student-developed application that helps users explore Minibus and Anbessa bus routes and manage saved journeys.

This document explains the information used by the application, where it is stored, and how it is handled.

## 2. Information used by the application

### Account information

Firebase Authentication processes the email address and password provided during registration and sign-in. Firebase also provides a unique user ID used to associate saved routes with the authenticated account.

### Saved journeys

When an authenticated user saves a route, the application stores:

- Route ID.
- Boarding stop ID.
- Alighting stop ID.
- Date and time the route was saved.

### Local preferences

The application stores the following preferences locally:

- Last-search stop IDs.
- Selected transport filter.
- AI-consent preference.

### Transport dataset

Route, stop, route-stop, and fare information is stored in the local Drift database.

## 3. Purpose of data use

| Information | Purpose |
|---|---|
| Email and password | Account registration and authentication. |
| Firebase user ID | Associate saved journeys with the correct account. |
| Saved route information | Retrieve and display saved journeys. |
| Last-search information | Restore the previous search. |
| Transport filter | Restore the selected transport filter. |
| AI-consent preference | Remember the user's consent choice. |
| Transport dataset | Display available routes, stops, and fares. |

## 4. Data storage and services

- **Drift and SQLite:** Store route, stop, route-stop, and fare information locally.
- **SharedPreferences:** Store the user's search and application preferences locally.
- **Firebase Authentication:** Handles account registration and sign-in.
- **Cloud Firestore:** Stores authenticated users' saved journeys under `users/{userId}/saved_routes`.

The Firestore rules included in the project restrict saved-route access to the authenticated account owner.

Firebase is a third-party service. Information sent to Firebase is handled according to Google's applicable service terms and privacy practices.

## 5. Information sharing

The Flutter application uses Firebase Authentication for account operations and Cloud Firestore for saved journeys.

Optional hosted suggestions send selected stop IDs, candidate route IDs and the preference to the FastAPI backend after explicit consent. The backend sends route names, types, endpoint names, stop counts, known fares and the preference to OpenAI. Account credentials and Firebase tokens are excluded. The OpenAI request disables response storage. Provider processing and retention are subject to applicable service terms and account settings.

Consent is stored locally and can be revoked through Hosted AI options. Local suggestions and journey search remain available without consent. See AI_FEATURE.md for configuration and failure handling.

Local transport data and preferences remain on the device.

## 6. User data controls

- Users can remove individual saved journeys through the application.
- Users can clear locally stored preferences and transport data by clearing application data or uninstalling the application.
- Authentication is managed through Firebase Authentication.
- The current application does not provide an account-deletion function.

## 7. Android permissions

The main Android manifest declares internet and coarse and fine location permissions. Location is used for the map and nearest-stop display.

Third-party Flutter plugins may contribute permissions through Android manifest merging.

## 8. Data safety summary

| Data | Purpose | Storage location | Transmitted externally | Retention or deletion | Security controls |
|---|---|---|---|---|---|
| Email and password | Register and authenticate | Firebase Authentication | Sent to Firebase Authentication over its SDK connection | Managed by Firebase; the app has no account-deletion flow | Firebase Authentication and TLS; password is not stored in the app database |
| Firebase user ID | Associate cloud data with an account | Firebase Auth state and Firestore path | Sent to Firebase services for authenticated requests | Follows the account and cloud record lifecycle | Firestore rules require the signed-in owner and validate saved-route fields |
| Saved route ID, boarding/alighting stop IDs, saved timestamp | Save and show journeys | Firestore `users/{userId}/saved_routes` | Sent to Cloud Firestore when a signed-in user saves or removes a journey | Retained until the user removes the entry or the cloud record is otherwise deleted | Firebase Auth and owner-scoped Firestore rules |
| Last-search stop IDs and transport filter | Restore the Home search | Local SharedPreferences | Stop IDs are also sent to FastAPI when the user makes a route/stop query; the preference itself is not sent as a profile | Remains on device until overwritten or app data is cleared | Platform application storage |
| Route, stop, route-stop and fare data | Search and display journeys | Local Drift/SQLite, loaded from the bundled dataset | Route/stop search requests go to the configured FastAPI service; the static dataset itself is not user data | Remains locally until app data is cleared or the app is removed | Data is bundled as app assets and stored in the app's local database |
| AI consent choice | Remember opt-in or revocation | Local SharedPreferences | The choice itself is not sent; an opted-in suggestion request sends selected stop IDs, candidate IDs and preference to FastAPI, which forwards route facts and preference to OpenAI | Remains until changed or app data is cleared; previously sent requests cannot be recalled | Request only after explicit consent; account credentials and Firebase tokens are excluded; OpenAI request disables response storage |
| Device location | Show current position and nearby stops | Used by the map while running; not saved in journeys | The app does not send the position to FastAPI. Map tile requests can reveal the viewed area and IP address to the configured tile service | Not persisted by this application | Android location permission; user can deny or revoke it in system settings |

The hosted API has not been deployed. When deployed, backend operational logs
and provider retention depend on the hosting and provider settings configured
by the operator; this repository does not establish those production settings.

## 9. Privacy commitment

The project aims to use information only for the application's stated functionality. Account information and saved journeys are handled through Firebase services, while transport information and user preferences are stored locally.

This policy describes the application's implemented data-handling behavior and is maintained as part of the project documentation.

## Device location and map tiles

When permission is granted, the map uses the device position to show the current-location marker and nearby stops. The app does not store the position in saved journeys. Map tile requests go to the configured tile service, by default OpenStreetMap, and can reveal the viewed area and IP address to that service. Location permission can be denied or changed in system settings.

Development uses local Firebase emulators with a demo project. Production uses the configured Firebase project. See ENVIRONMENTS.md for the separation.
