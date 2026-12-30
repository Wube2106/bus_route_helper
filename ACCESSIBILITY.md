# Accessibility - Bus Route Helper

## 1. Overview

Accessibility was considered during the development of the Minibus and Anbessa Bus Route Helper. The application uses Flutter Material components, visible labels, descriptive control text, and consistent navigation.

This document distinguishes implemented accessibility considerations and automated checks from manual accessibility checks that have not yet been verified.

## 2. Accessibility checklist

| Requirement | Implementation / verification | Status |
|---|---|---|
| Visible control labels | Search fields use visible From and To labels; primary actions have descriptive text. | PASS |
| Navigation consistency | Screens use consistent application navigation and standard Material controls. | PASS |
| Material semantic implementation | Standard Material controls provide built-in semantic information; manual TalkBack verification is tracked below. | PASS |
| Control identification | Interactive controls use descriptive text; the saved-route removal action provides a tooltip. | PASS |
| Loading, error, and empty feedback | Search, route details, and saved-route interfaces provide state-specific feedback. | PASS |
| Colour and readability | A consistent Material 3 theme and readable text labels are used. | PASS - implementation |
| Automated colour contrast checks | Six theme colour combinations were measured and passed their applicable contrast thresholds. | PASS - automated checks |
| Source-level colour inventory | Dart source files were reviewed for explicit colour definitions and theme colour usage; no additional hard-coded foreground/background combinations were identified. | PASS |
| Touch interaction | Standard Material buttons, dropdowns, and list controls are used. | PASS - implementation |
| Large-text scaling | Automated 200% text-scaling widget tests passed for Home, Search Results, Map, Route Details, Saved Routes, Sign In, and Compare Routes. | PASS — seven screens |

## 3. Automated colour contrast results

The Material 3 theme generated from seed colour `#0B6B3A` was tested using `test/accessibility_theme_test.dart`.

| Tested combination | Contrast ratio | Required threshold | Result |
|---|---:|---:|---|
| Normal text on surface | 16.30:1 | 4.5:1 | PASS |
| Map labels on map background | 13.25:1 | 4.5:1 | PASS |
| Button text on primary colour | 6.43:1 | 4.5:1 | PASS |
| Primary route line on map background | 4.98:1 | 3:1 | PASS |
| Secondary text on surface variant | 7.22:1 | 4.5:1 | PASS |
| Stop marker outline against white centre | 6.43:1 | 3:1 | PASS |

These results apply to the six tested colour combinations. They do not establish that every interface element or possible colour combination has been audited.

## 4. Screens reviewed

### Search screen

- Visible labels identify the origin and destination fields.
- The Find routes action is presented as a labelled button.
- Popular destinations are presented using interactive list controls.
- Missing selections receive user feedback.
- Loading, error, and empty states communicate search results and failures.
- The Home screen passed a 200% text-scaling widget test.

### Search Results screen

- Displays matching route information and comparison actions.
- The screen passed a 200% text-scaling widget test.

### Sign In screen

- Provides labelled authentication fields and sign-in actions.
- The screen passed a 200% text-scaling widget test.

### Compare Routes screen

- Displays route comparison information and labelled actions.
- The screen passed a 200% text-scaling widget test.

### Route details screen

- Route information and stops are presented with descriptive text.
- Loading, error, and missing-route states provide feedback.
- Stop loading, error, and empty states are handled.
- Fare information distinguishes loading, unavailable, and available values.
- Save route and View on map actions use labelled controls.
- The screen passed a 200% text-scaling widget test.

### Map screen

- Route information and stop labels are presented in the map interface.
- The route line and map labels use theme colours.
- The map screen passed a 200% text-scaling widget test.

### Saved Routes screen

- The screen provides account and saved-route information.
- Sign-in and sign-out actions use labelled controls.
- Saved journeys are presented with route information.
- The Remove action provides a tooltip.
- Loading, error, and empty states communicate the current screen status.
- The signed-in screen passed a 200% text-scaling widget test using a controlled test account and sample saved route.

## 5. Accessibility testing approach

The implementation review considered understandable labels, consistent navigation, readable text, clear feedback, and standard Flutter Material semantic behavior.

The source-level colour inventory review, six automated contrast checks, and 200% text-scaling widget tests passed within the documented scope. These automated checks do not replace manual assistive-technology testing.

## 6. Conclusion

The application includes accessibility-supporting interface practices, labelled controls, standard Material components, and clear state feedback. Six automated contrast checks, the source-level colour inventory review, and 200% text-scaling widget tests on all seven inventoried feature screens passed within their documented scope.

## 7. Final submission checks

The following checks remain separate from the completed M2 automated accessibility verification.

| Check | Scope | Status |
|---|---|---|
| Application ID | Confirm the final Android application ID and package configuration. | NOT YET VERIFIED |
| Application icon | Verify the final launcher icon on the Android build. | NOT YET VERIFIED |
| Build flavours | Verify the required build-flavour configuration, if applicable. | NOT YET VERIFIED |
| Hosted backend | Verify the deployed backend URL and connectivity from the release build. | NOT YET VERIFIED |
| Android build and installation | Verify a successful Android build and installation on a device. | NOT YET VERIFIED |
| Manual TalkBack testing | Navigate the application using TalkBack on an Android device. | NOT YET VERIFIED |
| Runtime platform and system accessibility review | Check relevant device-level surfaces and runtime states. | NOT YET VERIFIED |

## Phase 6 verification

Automated screen tests passed at 360px and 900px, including the existing 200% text-scaling and selected contrast checks. The icon-only buttons reviewed have tooltips. New tests verify clear loading, empty and error messages on Home, Results, Compare and Saved screens. TalkBack navigation and physical-device accessibility remain unverified. See [QA_PHASE6.md](QA_PHASE6.md).
