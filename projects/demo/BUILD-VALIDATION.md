# Android build smoke test

This folder is the minimal Godot 4.4.1 Android export validation project for GameTork Engine.

The `GameTork AI - Godot Game APK` workflow should import this project, export a debug APK, and upload it as `GameTork-Game-Android-APK`. A successful workflow run and artifact are required before calling the build verified.


## Current CI behavior

A push that changes files under exactly one `projects/<game-name>/` directory automatically selects that directory for the Android APK export. The workflow checks the Android preset, imports the Godot project, verifies that the APK exists and is a valid ZIP archive, then uploads the APK artifact for 14 days.

Build trigger smoke test: the workflow now fetches parent history before resolving the changed project directory.

Preset validation retest: malformed Android preset entry removed; CI will re-import and export this demo.

Verbose export diagnostic run: the Android preset still reports configuration errors after project import; the next CI run includes verbose Godot export diagnostics to identify the exact setting.


## Debug signing and runtime smoke test

The CI runner creates a temporary Android debug keystore for each build and supplies it through Godot's documented `GODOT_ANDROID_KEYSTORE_DEBUG_*` environment variables. Before exporting, CI runs the project headlessly for a short smoke test. The keystore is ephemeral and is never committed or uploaded.
