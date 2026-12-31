# GameTork AI Game Generation

## Current workflow

1. The user enters a game request and an API key for Gemini, OpenAI, or Anthropic.
2. GameTork queries the provider's model list and ranks supported generation models by model family. The strongest ranked model is attempted first. Rate-limit, quota, unavailable-model, and transient server errors cause fallback to the next listed model.
3. A concept response is shown first. The user then explicitly starts Godot project generation.
4. The selected model returns a JSON bundle containing complete Godot 4.4.1 files. The app validates file paths, duplicate paths, required project files, file count, and total size.
5. The app writes the project as a single Git commit using the GitHub Git Data API. Existing repository files are not overwritten; a new `projects/<game-slug>/` directory is selected.
6. A push to `projects/**` starts the Godot Android APK workflow. The workflow detects the changed game folder, imports it, exports a debug APK, checks that the APK is a valid ZIP, and uploads the artifact.

## First-time setup in the Android app

- Enter the AI provider and its API key.
- Create a GitHub fine-grained personal access token for this repository.
- Grant `Contents: Read and write` and `Actions: Read-only`; repository metadata read access is required.
- Enter `hasan61665/GameTork-Engine` and the existing branch `feature/github-game-build-pipeline`.
- Verify the GitHub connection before asking the app to generate a Godot project.

The Android wrapper encrypts saved API and GitHub tokens with AES-GCM using a key held in Android Keystore. In a browser without the Android bridge, tokens are session-only. Never paste tokens into a chat or commit them to the repository.

## Important limits

- Model quotas are not exposed as reliable remaining-quota counters by the provider model-list endpoints. GameTork detects quota/rate-limit errors when a request is actually made and retries another model. It rechecks the model list on each new request.
- The generated result is a playable-slice attempt, not an automatic guarantee of a finished commercial game. Large 3D open worlds, complex animation systems, realistic assets, and extensive content need iterative generation and review.
- The current workflow validates/imports and exports the project, but it does not yet run a full gameplay test suite or automatically read failed build logs and repair the code in a closed loop.
- The Bloodshot workflow remains experimental. Bloodshot exports assets; Godot remains responsible for gameplay, physics, input, and Android runtime.
- APKs produced by the current workflow are debug-signed test builds. A release build for Play Store distribution requires a user-controlled release keystore and signing credentials.

## Build result

Open the repository's Actions tab and select **GameTork AI - Godot Game APK**. Download the `GameTork-Game-Android-APK` artifact from a successful run. Artifacts are retained for 14 days.
