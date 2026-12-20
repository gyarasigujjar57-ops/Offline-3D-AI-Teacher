# Asset requirements and current status

## Selected free character source

Selected source:
- Repository: https://github.com/memoriesrohit/avatar-studio
- Browser exporter: https://memoriesrohit.github.io/avatar-studio/

The upstream README documents full-body skinned characters, a skeleton, 52 ARKit facial blendshapes, natural blinking and 13 motion-captured clips. GLB export is documented for Godot. Avatar Studio's code is MIT; its characters and motion capture are from Microsoft's Rocketbox Avatar Library under MIT. Preserve the upstream copyright and third-party notices when redistributing.

Recommended initial character: male Noah, office-formal outfit, neutral expression.

**Important:** Avatar Studio is a browser-based Three.js editor/exporter, not a Godot plugin. We use it to export a GLB; we do not embed its web editor into the Android APK.

Expected final asset path:
`res://assets/characters/teacher.glb`

The GLB has not yet been exported into this repository. The existing Noah-specific loader remains unchanged until the new binary asset is actually supplied and inspected.

## Current code already present

- `scripts/teacher_model_loader.gd`: currently loads `res://assets/characters/noah_smart.glb` and retains the geometric fallback if missing or import fails.
- `scripts/teacher_actions.gd`: attempts to play available animation clips by name.
- `scripts/teacher_lip_sync.gd`: drives the jawOpen morph from the audio spectrum. This is amplitude-driven mouth movement, not phoneme-accurate Hindi lip-sync.
- `scripts/lesson_player.gd`: reads local JSON lesson events and can use an assigned AudioStream as its timeline clock.
- `scripts/board_writer.gd`: displays authored sample strokes. It does not convert arbitrary PDF pages into natural handwriting.

## Remaining model/animation work

After exporting and placing the Avatar Studio GLB:
1. Verify the file is a valid GLB 2.0 and inspect the actual node, skeleton, animation and morph-target names.
2. Update the loader path to `teacher.glb` only after the file is present.
3. Verify full-body framing, feet placement, camera scale, materials and Android memory use.
4. Map the real exported clips to idle, talk, walk, wave, think and other actions.
5. Add a marker attachment to the hand and verify a marker-holding pose.
6. Build a board-writing controller that synchronizes hand movement with authored board strokes.
7. Add facial expression and named viseme control. Accurate audio lip-sync requires phoneme/viseme timing or a suitable on-device audio-to-face model; a GLB does not generate this data itself.

## Voice and lesson assets

Use local WAV or OGG recordings. Each lesson should include:
- One complete recording or numbered audio segments.
- A matching script with exact spoken words.
- Timing data for board actions, teacher gaze, gestures and facial cues.
- Optional authored vector strokes for every written line or diagram.

A screenshot or flattened PDF does not contain original pen-stroke order. Showing a page and reconstructing natural handwriting are separate features.

## Constraints and validation

- Free/open-source assets only; no paid downloads, paid APIs or recurring server dependency.
- Do not upload identity documents or other sensitive personal records as sample assets.
- No Godot runtime compile, Android import/performance test or APK export has been confirmed yet. Treat these as pending until actually tested on the target phone.

See [docs/AVATAR_STUDIO_INTEGRATION.md](docs/AVATAR_STUDIO_INTEGRATION.md) for the export and integration checklist.
