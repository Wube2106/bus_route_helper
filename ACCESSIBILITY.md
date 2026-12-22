# Accessibility — Bus Route Helper

## 1. Overview

Accessibility was considered during the development of the Bus Route Helper application. The interface uses Flutter Material components, visible control labels, and consistent screen structures to support usability.

## 2. Accessibility considerations

The following areas were reviewed in the application:

| Area | Implementation and consideration |
|---|---|
| Visible labels | Search controls use visible From and To labels. |
| Navigation | The application uses consistent screen navigation and standard Flutter controls. |
| Screen-reader support | Standard Material controls provide their built-in semantic behavior. |
| Control identification | Interactive controls use descriptive text, and the saved-route removal action provides a tooltip. |
| Feedback | Search and saved-route screens provide loading, error, and empty-state feedback. |
| Colour and readability | The application uses a consistent Material 3 theme with a green seed colour and readable text labels. |
| Touch interaction | Standard Material buttons, dropdowns, and list controls are used throughout the reviewed screens. |
| Text scaling | The interface uses Flutter's text and layout components to support platform text scaling. |

## 3. Screens reviewed

### Search screen

- Visible labels identify the origin and destination fields.
- The Find routes action is presented as a labelled button.
- Popular destinations are presented using interactive list controls.
- Missing selections receive user feedback.
- Loading and error states provide feedback during route searches.

### Saved Routes screen

- The screen provides clear account and saved-route information.
- Sign-in and sign-out actions use labelled controls.
- Saved journeys are presented with route information.
- The Remove action provides a tooltip.
- Loading, error, and empty states communicate the current screen status.

## 4. Accessibility testing approach

The project uses standard Flutter Material components and semantic properties to support accessible interaction.

The main accessibility considerations include:

- Understandable labels and control descriptions.
- Consistent navigation and interaction.
- Readable text and clear feedback.
- Avoiding reliance on colour alone to communicate important information.
- Supporting platform accessibility settings.

## 5. Conclusion

Accessibility considerations were incorporated into the application interface and reviewed in the Search and Saved Routes screens. The implementation follows Flutter Material design conventions and provides labelled controls and user feedback for important application states.

