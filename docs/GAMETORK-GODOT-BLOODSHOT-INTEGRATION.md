# GameTork Godot + Bloodshot integration

## Roles

- Godot 4.x is the interactive game runtime and Android export target.
- Bloodshot is a Linux/macOS code-first 3D/film authoring tool. It can export static Scene3D geometry as GLB with `--export-glb <file> --at <frame>`.
- The handoff format is GLB/glTF 2.0. Godot imports the GLB; GameTork's editor bridge adds it to the current scene.

## Current implementation in this branch

- `godot/addons/gametork_bloodshot`: Godot EditorPlugin to select a GLB and add it to the open 3D scene.
- `.github/workflows/gametork-bloodshot-glb.yml`: manually dispatched Linux build pipeline. It takes a Blood source file from this repository, builds it with Bloodshot's pinned toolchain and exports a GLB artifact.
- `.github/workflows/gametork-game-project.yml`: existing Godot Android debug APK export pipeline.

## Use

1. Add a Godot project under `projects/<game>/` and copy the addon into its `addons/` directory.
2. Enable the plugin in Project Settings > Plugins.
3. Add a Blood source asset recipe under the repository (for example `projects/assets/car.blood`). Its module namespace must be `bloodshot.car` when `asset_name` is `car`; follow the Bloodshot film conventions and keep the exported geometry in a static `Scene3D`.
4. Run **GameTork Bloodshot GLB Asset Build** from GitHub Actions with that source path. Download the `GameTork-Bloodshot-GLB` artifact and place its GLB in the Godot project's asset folder.
5. Open the 3D scene and import the GLB through the bridge. Then run the Godot Android APK workflow.

## Limitations and verification

The Bloodshot workflow is an experimental integration and has not yet been run in this repository. Bloodshot's Linux setup requires a substantial native toolchain and graphics/media dependencies; the workflow may need dependency adjustments after its first run. This pipeline is not a persistent cloud server and does not execute Bloodshot on the Android phone. The GLB bridge handles static geometry/material import, not automatic rig/animation retargeting or gameplay logic. Never treat an unverified build as a successful APK.
