# Copilot / Agent Instructions for this repo

Purpose: help AI coding agents be productive quickly in this Flutter app.

Quick start
- Run dependencies: `flutter pub get`
- Run on a device/emulator: `flutter run -d <device-id>` (Android emulator, iOS simulator, or `-d windows` on Windows)
- Build release APK: `flutter build apk --release`
- Run tests: `flutter test` (only a sample widget test currently)

Big picture (what to know first)
- This is a small Flutter UI demo. Entry point: [lib/main.dart](lib/main.dart#L1-L40) which creates a `MaterialApp` and sets `home` to the splash screen.
- Screens live in `lib/pages/` — current screens: [splash.dart](lib/pages/splash.dart#L1-L80), [login.dart](lib/pages/login.dart#L1-L80), [homepage.dart](lib/pages/homepage.dart#L1-L200).
- Navigation: uses imperative navigation (`Navigator.push` / `Navigator.pushReplacement`) and `MaterialPageRoute` (no named routes or route generator).

Project patterns & conventions
- UI-first code: many widgets are defined inline or as helper methods (for example, `alarmCard(...)` inside `HomePage` in [lib/pages/homepage.dart](lib/pages/homepage.dart#L1-L200)). Prefer extracting repeated UI into small reusable widgets under `lib/widgets/` if adding features.
- State: there is no global state management library. Use local `StatefulWidget` when necessary; consider introducing `Provider` / `Riverpod` only if multiple screens need shared state.
- Models: there is no `lib/models` content yet — add typed model classes there when you introduce data structures.
- Assets & fonts: `pubspec.yaml` currently has no custom assets configured; update `pubspec.yaml` and commit assets under `assets/` when adding images/fonts. See [pubspec.yaml](pubspec.yaml#L1-L200).

Integration & dependencies
- Current dependencies are minimal: `flutter` and `cupertino_icons` (see `pubspec.yaml`). There are no network, database, or native plugin integrations yet.
- When adding plugins, run `flutter pub get` and update platform folders (Android `android/`, iOS `ios/`) as required.

Build / test / debug workflows to expect
- Typical local iteration: `flutter run` → edit → hot reload (`r`) or hot restart (`R`).
- To debug layout issues, use Flutter DevTools / Inspector.
- CI: no GitHub Actions config present. For CI, run `flutter pub get`, `flutter analyze`, and `flutter test`.

Code changes guidance (concrete examples)
- Adding a new screen: create `lib/pages/your_screen.dart`, export a `StatelessWidget`/`StatefulWidget`, then navigate using:

  Navigator.push(context, MaterialPageRoute(builder: (_) => YourScreen()));

- Extracting `alarmCard` into a widget: create `lib/widgets/alarm_card.dart`, convert params to final fields, and replace calls in [lib/pages/homepage.dart](lib/pages/homepage.dart#L1-L200).

What to avoid / watchouts
- Don't assume named routes — the codebase uses direct `MaterialPageRoute` navigation.
- There is no current API/backend — if you add networking, add clear feature flags and follow typical Flutter plugin setup for each platform.
- Keep `debugShowCheckedModeBanner: false` behavior consistent in `MaterialApp` unless testing UI that requires the banner.

References (key files)
- Entry: [lib/main.dart](lib/main.dart#L1-L40)
- Screens: [lib/pages/splash.dart](lib/pages/splash.dart#L1-L80), [lib/pages/login.dart](lib/pages/login.dart#L1-L120), [lib/pages/homepage.dart](lib/pages/homepage.dart#L1-L200)
- Dependencies: [pubspec.yaml](pubspec.yaml#L1-L200)

If something is unclear or you want me to expand any section (routing, testing, extracting widgets, or adding CI), tell me which area to iterate on.
