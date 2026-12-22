# Privacy Policy and Data Safety — Bus Route Helper

**Last reviewed:** 22 December 2026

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

The current Flutter source does not implement an HTTP client for the separate FastAPI backend or an external AI service. The AI-consent preference is stored locally and does not itself transmit journey information to an AI provider.

Local transport data and preferences remain on the device.

## 6. User data controls

- Users can remove individual saved journeys through the application.
- Users can clear locally stored preferences and transport data by clearing application data or uninstalling the application.
- Authentication is managed through Firebase Authentication.
- The current application does not provide an account-deletion function.

## 7. Android permissions

The main `android/app/src/main/AndroidManifest.xml` does not explicitly declare application permissions.

Third-party Flutter plugins may contribute permissions through Android manifest merging.

## 8. Data safety summary

| Data | Storage | Purpose | User control |
|---|---|---|---|
| Email address | Firebase Authentication | Account access | Managed through authentication account controls |
| Password | Firebase Authentication | Account access | Managed through Firebase Authentication |
| Firebase user ID | Firebase services | Account association | Used for authenticated account features |
| Saved route and stop IDs | Cloud Firestore | Save and retrieve journeys | Individual journeys can be removed |
| Saved-route creation date | Cloud Firestore | Record when a journey was saved | Removed with the saved journey |
| Last-search stop IDs | Local SharedPreferences | Restore search | Clear application data |
| Transport filter | Local SharedPreferences | Restore preference | Clear application data |
| AI-consent preference | Local SharedPreferences | Remember consent choice | Clear application data |
| Route, stop, and fare records | Local Drift database | Provide transport information | Clear application data |

## 9. Privacy commitment

The project aims to use information only for the application's stated functionality. Account information and saved journeys are handled through Firebase services, while transport information and user preferences are stored locally.

This policy describes the application's implemented data-handling behavior and is maintained as part of the project documentation.

