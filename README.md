# Habit Tracker

A Flutter app for tracking daily habits with Material 3 design, localization (TR/EN), and data persistence.

## Setup/Run

```bash
flutter pub get
flutter run
```

## Features

- **Habit Management**: Add, edit, delete habits
- **Daily Tracking**: Toggle daily completion for each habit
- **Progress Visualization**: Weekly success chart and 7-day view
- **Data Persistence**: SharedPreferences with JSON serialization
- **Notifications**: Test notifications with Android 13+ permission handling
- **Themes**: Light/Dark/System theme support
- **Localization**: Turkish and English language support
- **Data Management**: Export/Import habits as JSON

## 10-Item Manual Test Checklist

1. **Onboarding Flow**: On first launch, does onboarding appear? After "Get Started", does it stop appearing?

2. **Sample Data**: If there's no data, are 2–3 sample habits added automatically?

3. **Add Habit Validation**: Add habit: is empty name prevented?

4. **Edit Persistence**: Edit screen: does name update persist?

5. **Delete Functionality**: Delete: does the list update correctly?

6. **Daily Toggle**: "Today ✓": does it toggle today? After the date changes, is it clear again?

7. **Detail View**: Detail screen: is the last-7-days table correct? Is the chart's percentage correct?

8. **Data Persistence**: Restart the app: does data persist? (shared_preferences)

9. **Settings**: Do theme (Light/Dark) and language (TR/EN) apply instantly and persist?

10. **Notifications**: "Test notification in 5s": does it work? Is Android 13+ permission requested properly?

## Architecture

- **Models**: Habit data model with JSON serialization
- **Repository**: SharedPreferences data persistence layer
- **Services**: Notification service with permission handling
- **Screens**: Modular screen components
- **Widgets**: Reusable UI components
- **Theme**: Material 3 light/dark theme system
- **Localization**: Runtime language switching (TR/EN)

## Dependencies

- `shared_preferences`: Data persistence
- `flutter_local_notifications`: Push notifications
- `fl_chart`: Progress visualization charts
- `flutter_localizations`: Flutter SDK localization support