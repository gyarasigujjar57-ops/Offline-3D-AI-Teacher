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
This is the first 3D scene foundation, not a finished AI teacher and not an APK. The teacher is currently a geometric placeholder, without realistic face, rig, lip-sync or gestures. The board is a visual base; lesson authoring, PDF/OCR, recorded-audio synchronization, handwriting strokes and local AI are not implemented yet.

## Planned build order
1. Stable 3D studio and camera framing.
2. Replace placeholder with a properly rigged, licensed 3D teacher model.
3. Board writing/erase/highlight system with stroke-timeline data.
4. Recorded voice import and timeline synchronization.
5. Local lesson package, PDF/text/image/video ingestion and offline storage.
6. Optional on-device speech/AI features after device performance testing.
7. Android export, install and real-device testing.

## Hardware and offline limits
A fully autonomous model that can understand arbitrary PDFs, teach naturally, generate Hindi speech and animate a realistic human entirely offline can be too demanding for a 4 GB RAM phone. The project will first use deterministic lesson timelines and local media; AI features will be added only if they run acceptably on the target device.

A PDF page or flattened image does not contain the original pen-stroke order. Natural board-writing animation requires vector strokes or an authored drawing sequence.

## License
To be decided before distributing third-party models, fonts, audio or other assets.


## Second implementation step: board stroke demo
- Added `scripts/board_writer.gd`: reveals authored line segments one at a time using an ImmediateMesh.
- Added `scripts/teacher_actions.gd`: basic procedural head/arm pose actions for the placeholder character.
- Connected the board writer to the main classroom scene.
- Keyboard demo controls (desktop/editor testing): Space = play authored stroke demo, C = clear board, 1 = face camera, 2 = look at board, 3 = point toward board.

These are prototype controls and authored sample strokes, not handwriting recognition or automatic PDF-to-stroke conversion. Android touch controls are not added yet. No Godot runtime test or APK export has been performed in this environment.


## Third implementation step: Android touch UI
- Repaired classroom startup wiring so the board writer and teacher action controller are connected from the main scene.
- Added an on-screen touch panel with board text input, demo writing, clear, face-camera, look-at-board and point controls.
- Board text is currently a simple 3D text label. It is not handwriting and does not yet create spoken lessons.
- The UI is implemented in GDScript; it has not been compiled or tested on an Android device yet.

## Assets required from the project owner
The repository still needs a licensed rigged human teacher model (GLB), its animation set, and the owner's recorded voice/audio files before realistic teaching and voice synchronization can be implemented. See [ASSET_REQUIREMENTS.md](ASSET_REQUIREMENTS.md) for the exact checklist.


## Fourth implementation step: offline lesson timeline
- Added `scripts/lesson_player.gd` to load a local JSON lesson, process timed teaching events, update the board text and trigger the available teacher placeholder actions.
- Added `lessons/demo_lesson.json`, a short Hindi sample lesson timeline.
- Added touch controls to load, play, pause and stop the sample lesson.
- The controller supports an AudioStreamPlayer clock if a local audio stream is assigned in a future import workflow. No voice file or audio import UI is included yet.
- The sample lesson is a timed scripted demo, not AI-generated teaching or PDF understanding.
- No Godot compile/run or Android device test has been performed.


## Noah Smart GLB integration (loader added; asset placement and runtime test pending)
- Added a runtime loader for `res://assets/characters/noah_smart.glb`.
- When that file is present and Godot imports it as a PackedScene, the loader instantiates it, copies the placeholder's initial transform, hides the geometric fallback and starts the `Idle` animation if found.
- If the GLB is missing or fails to import, the geometric placeholder stays visible.
- Place the supplied file at the exact path above. The binary model itself has not been committed to this repository by this change.
- The GLB was inspected structurally, but no Godot import, rendering, animation or Android performance test has been run. See `assets/characters/README.md` for the asset notes.
