# Pingping

Pingping is a simple Flutter app for scheduling local alerts with tones and
custom vibration patterns.

## Features

- Schedule local notifications by date and time
- Configure vibration bursts, duration, and pauses on Android
- Enable or disable the system notification tone
- Browse scheduled alerts in a calendar
- Choose from five Material 3 color themes
- Follow the system, light, or dark appearance
- Keep alerts and appearance preferences between launches

## Getting started

Install the latest stable [Flutter SDK](https://docs.flutter.dev/get-started/install),
then run:

```sh
flutter pub get
flutter run
```

Use a physical Android or iOS device to test notifications.

## Platform notes

- **Android:** Supports custom vibration patterns. Exact alarms require system
  permission on recent Android versions; alerts may be delayed when permission
  is not granted.
- **iOS:** Supports scheduled notifications and tones, but Apple does not allow
  apps to define custom notification vibration patterns.

## Project structure

```text
lib/
  core/theme/            Themes and appearance preferences
  features/alerts/
    data/                Local persistence
    domain/              Alert model
    presentation/        Screens, widgets, and state
    services/            Notification scheduling
```

Built with Flutter and Material 3.
