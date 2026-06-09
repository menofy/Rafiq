# Rafiq App

A Flutter application built with Clean Architecture and feature-based structure.

## Project Overview

`rafiq_app` is a multi-feature Flutter app with specialist, guardian, admin, and authentication modules. The codebase follows a clean architecture approach, with separation between:

- `lib/core` — common theme, utilities, extensions, and shared helpers
- `lib/features` — feature modules grouped by domain
- `lib/features/specialist` — specialist feature UI, data, domain, and presentation logic

## Key Technologies

- Flutter
- Dart
- flutter_bloc
- Clean Architecture pattern
- Freezed + json_serializable
- Easy Localization
- Google Sign-In
- Zego UIKit prebuilt call
- Video player / webview / file upload / notifications

## Setup

1. Install Flutter SDK and required platform tools.
2. Open the project in your IDE.
3. Run:

```bash
flutter pub get
```

4. To launch the app:

```bash
flutter run
```

## Recommended Workflow

- Keep `pubspec.lock` in the repository if you want deterministic dependency versions.
- Do not commit generated files or build artifacts.
- Use the existing `.gitignore` to exclude:
  - `.dart_tool/`
  - `.pub/`
  - `build/`
  - `node_modules/`
  - `.metadata`
  - `.gradle-home/`
  - `*.iml`
  - `.idea/`
  - generated Gradle / build files

## Project Structure

- `android/` — Android native project files
- `ios/` — iOS native project files
- `lib/` — Flutter application source code
- `assets/` — images, icons, lottie animations, localization files
- `pubspec.yaml` — Flutter package configuration
- `README.md` — project documentation

## Notes

- Do not delete `pubspec.lock` unless you intentionally want dependency versions to refresh.
- Keep source code, assets, and configuration files intact.
- Generated or environment-specific directories should remain ignored by Git.

## Contact

If you need help with project structure, code cleanup, or deployment, feel free to ask.
