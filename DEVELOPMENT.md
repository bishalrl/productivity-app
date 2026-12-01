# LifeOS Development Tracker

Package name remains `mydays`. Product name in the UI is **LifeOS**.

## Completed features

### Phase 1 — Foundation

- Clean Architecture feature folders under `lib/`
- Riverpod wiring and dependency providers
- Firebase Auth email/password sign-in and sign-up
- Firestore user profile bootstrap on auth
- Device registration under `users/{uid}/devices/{deviceId}`
- Persistent local device ID via SharedPreferences
- Throttled `lastActiveAt` / `lastHeartbeatAt` updates on app resume
- Light/dark Material 3 themes
- Auth gate with GoRouter
- Five-tab shell: Dashboard, Schedule, History, Analytics, Settings
- Dashboard shows signed-in user + current device
- Settings lists registered devices and supports sign-out
- Firestore security rules scaffold (`firebase/firestore.rules`)
- Unit tests for throttle, auth repository, device repository
- Widget smoke test for sign-in page

## Pending features

- Phase 2: Schedule CRUD, recurrence, Kathmandu default timetable seed, offline schedule cache
- Phase 3: Local notifications, hydration reminders, prefs, dedupe
- Phase 4: Active-device selection, FCM routing, fallback-to-all
- Phase 5: Activity tracking, summaries, audit events
- Phase 6: Analytics charts and trends
- Phase 7: Optional AI agent
- Phase 8: Multi-platform production hardening

## Known issues

- `lib/firebase_options.dart` is a **placeholder**. Live Auth/Firestore requires `flutterfire configure` against your Firebase project.
- **iOS crash (fixed 2026-12-01):** launching with placeholder `REPLACE_ME` API keys aborted in `FIRInstallations validateAPIKey`. Bootstrap now skips Firebase init when options are placeholders and opens the sign-in UI instead.
- End-to-end Firebase Auth cannot be verified in CI without project credentials.
- `firebase_messaging` is depended on for later phases but not wired in Phase 1.
- Watching all devices in Settings is acceptable for a personal account; avoid broader collection listeners elsewhere.

## Architecture decisions

1. **Flutter + Firebase only** — Auth, Firestore, FCM; no Supabase.
2. **Riverpod** for DI and state; feature-first Clean Architecture.
3. **material_ui** — Flutter 3.50 deprecates `package:flutter/material.dart`; UI imports `package:material_ui/material_ui.dart`.
4. **Hive initialized early** for upcoming offline schedule cache; SharedPreferences holds device id + throttle stamps.
5. **Throttled activity writes** (5 minutes) to protect Firestore free-tier quotas.
6. **Cloud Functions deferred** until remote notification routing cannot be done safely on-device.
7. **Append-only event history** planned for Phase 5; schedule template edits must not erase instance history.

## Platform-specific limitations

- **iOS / macOS:** Limited background execution; heartbeats primarily while app is active/foregrounded.
- **Android:** OEM battery optimizations may delay later local notifications; boot reschedule required in Phase 3.
- **Windows / macOS FCM:** Desktop push support varies; local notifications remain the reliability path.
- **Active device detection:** Estimated from last-seen timestamps only; OS cannot expose other devices’ unlock state.

## Firebase setup (required for live Phase 1)

Open-source policy: each contributor uses their **own** Firebase project. Personal
Firebase config files are gitignored (see root `.gitignore`).

1. Create one Firebase project.
2. Enable **Email/Password** in Authentication.
3. Create a Firestore database.
4. Deploy rules: `firebase deploy --only firestore:rules` (from repo root).
5. Create local options from the example, then configure:
   ```bash
   cp lib/firebase_options.example.dart lib/firebase_options.dart
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
6. Confirm `lib/firebase_options.dart` no longer contains `REPLACE_ME`.
7. Add Android/iOS/macOS/Windows apps in the Firebase console as needed.
8. Do **not** commit `lib/firebase_options.dart`, `google-services.json`,
   `GoogleService-Info.plist`, `.firebaserc`, or service-account JSON.

## Next implementation steps

1. Configure Firebase and verify sign-in on at least one platform.
2. Start Phase 2: schedule templates + daily instances + Realtime listeners scoped to today.
3. Seed the editable Kathmandu default timetable after first login.
4. Keep Firestore listeners minimal (today’s instances + current device).
