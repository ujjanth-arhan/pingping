# Pingping

A focused Flutter app for scheduling local alerts with an optional system tone
and configurable vibration bursts. It includes a calendar with alert markers
and five persisted Material 3 color themes with system, light, and dark modes.

## Structure

```text
lib/
  core/theme/                         Material 3 theme
  features/alerts/
    domain/                           Alert model
    data/                             Local persistence
    services/                         Platform notification scheduling
    presentation/                     Controller, screen, and widgets
```

## Run

```sh
flutter pub get
flutter run
```

Use a physical Android or iOS device when testing notifications. Android
supports the custom burst count, vibration duration, and pause duration. iOS
only exposes the system notification vibration and does not allow apps to
define a custom vibration pattern.

On Android 12 and newer, the app requests exact-alarm access. If access is not
granted, it still schedules the alert using Android's inexact idle-safe mode.
The operating system can delay inexact alerts.

The UI follows Flutter's current Material 3 components and date/time picker
guidance: <https://docs.flutter.dev/ui>.
