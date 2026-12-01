# LifeOS (`mydays`)

Cross-platform personal productivity system built with Flutter and Firebase.

## Platforms

Android, iOS, macOS, Windows (single Firebase project, one account).

## Phase 1

Authentication, device registration, throttled activity stamps, and the five-tab app shell.

See [DEVELOPMENT.md](DEVELOPMENT.md) for progress, architecture decisions, and Firebase setup.

## Run

```bash
flutter pub get

# Firebase (use your own project — configs are gitignored for open source)
cp lib/firebase_options.example.dart lib/firebase_options.dart
dart pub global activate flutterfire_cli
flutterfire configure

flutter run
```

Never commit `lib/firebase_options.dart`, `google-services.json`, or `GoogleService-Info.plist`.

## Test

```bash
flutter test
```
# productivity-app
