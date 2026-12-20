# Offline 3D AI Teacher

A standalone Android-first, offline teaching-studio project. This repository is separate from DRS Study World, BHARAT AI and Vajra/RAM.

## Current foundation
- Godot 4 project configured for the mobile-compatible Compatibility renderer.
- Fixed studio room, camera, large digital board and assembled teacher placeholder.
- No capsule primitive is used.
- No network service, cloud API or paid API is required by this foundation.

## Open the project
1. Install Godot 4.x on a computer (the editor/export workflow is not reliably available on every Android phone).
2. Import this repository folder as a Godot project.
3. Run the main scene.

Main scene: `res://scenes/main.tscn`

## Important status
This is a 3D scene foundation, not a finished AI teacher and not an APK. The project has a geometric fallback teacher and a GLB loader. A selected character source does not mean the exported character file is already installed. No Android APK build or device test is claimed.

## Selected character source: Avatar Studio
- Upstream source: https://github.com/memoriesrohit/avatar-studio
- Browser exporter: https://memoriesrohit.github.io/avatar-studio/
- Planned export: male Noah character as GLB, placed at `res://assets/characters/teacher.glb`.
- The source documents a skinned rig, 13 motion-captured clips and 52 ARKit facial blendshapes.
- Avatar Studio is a browser-based Three.js exporter, not a Godot plugin. The APK should use the exported GLB, not embed the browser editor.
- The GLB still needs to be exported, added to this repository, imported and tested in Godot. The existing Noah-specific loader remains in place until that asset is actually supplied.
- Keep the Avatar Studio MIT license and Microsoft Rocketbox third-party copyright/notice with redistributed assets.

See [docs/AVATAR_STUDIO_INTEGRATION.md](docs/AVATAR_STUDIO_INTEGRATION.md) and [ASSET_REQUIREMENTS.md](ASSET_REQUIREMENTS.md).

## Planned build order
1. Stable 3D studio and camera framing.
2. Export and integrate the selected rigged character GLB.
3. Verify animation and facial morph targets in Godot.
4. Board writing/erase/highlight system with stroke-timeline data.
5. Recorded voice import and timeline synchronization.
6. Local lesson package, PDF/text/image/video ingestion and offline storage.
7. Optional on-device speech/AI features after device performance testing.
8. Android export, install and real-device testing.

## Hardware and offline limits
A fully autonomous model that can understand arbitrary PDFs, teach naturally, generate Hindi speech and animate a realistic human entirely offline can be too demanding for a 4 GB RAM phone. The project will first use deterministic lesson timelines and local media; AI features will be added only if they run acceptably on the target device.

A PDF page or flattened image does not contain the original pen-stroke order. Natural board-writing animation requires vector strokes or an authored drawing sequence.

## Existing prototype systems
- `scripts/board_writer.gd`: reveals authored sample line segments; not handwriting recognition.
- `scripts/teacher_actions.gd`: teacher action controller with animation-aware and procedural fallback behavior.
- `scripts/lesson_player.gd`: local JSON lesson timeline and timed events.
- `scripts/teacher_lip_sync.gd`: amplitude-driven jaw morph control; not phoneme-accurate Hindi lip-sync.
- `scripts/teacher_model_loader.gd`: current GLB loader, still configured for `assets/characters/noah_smart.glb` until the Avatar Studio export is available.

These are prototype systems. Godot compile/run, GLB import and Android device validation are still pending.

## License
Review and preserve all third-party notices for models, fonts, audio and other assets before redistribution.
