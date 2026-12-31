# GameTork AI GitHub build integration

This branch adds a separate Godot game-project Android export workflow. It does not replace the existing GameTork Engine workflows or files.

## What it does
- Watches `projects/**` and starts an Android export when a Godot project changes.
- Can also be started manually from GitHub Actions with a `project_path` input.
- Imports the selected Godot project, exports an Android debug APK, and stores the APK as a 14-day workflow artifact.

## Required project structure
Each generated game must be placed in its own folder, for example:

```
projects/
  my-first-game/
    project.godot
    export_presets.cfg
    ...
```

The project must contain an Android export preset whose name is exactly `Android`. Android export settings, package identifier, assets, and required plugins must be configured by the project-generation agent before export.

## Important limitations
- This workflow builds an existing Godot project; it does not generate the game by itself.
- Bloodshot is not run in this workflow. It needs a separate Linux-compatible install/build and asset-export integration that must be validated first.
- GitHub Actions is a temporary build runner, not a persistent cloud workstation.
- The workflow currently creates a debug APK. A signed Play Store release requires a keystore and GitHub repository secrets; never commit signing keys or API keys.

## Next integration step
The Android app needs a GitHub App Device Flow client ID before it can offer one-tap account linking. The GitHub App must be registered and Device Flow enabled in GitHub settings. Do not put a private key or personal access token in the Android app.
