# Asset requirements and current status

## Selected free character source

Preferred source for this Godot project:
- Repository: https://github.com/memoriesrohit/avatar-studio
- Browser exporter: https://memoriesrohit.github.io/avatar-studio/

It provides full-body skinned characters, a skeleton, 52 ARKit facial blendshapes, natural blinking and 13 motion-captured clips. Its GLB export is documented for Godot. The code is MIT; the characters and motion capture are Microsoft Rocketbox assets under MIT, with copyright and notice details in the upstream third-party notice. Keep those notices with redistributed assets.

The project owner's previously inspected Noah Smart GLB was reported to contain 12 meshes, 80 joints, 13 clips and 52 facial morph targets, including jawOpen. This is already a suitable first integration candidate; do not replace it blindly. The file is not currently committed in this repository. Expected path:
`assets/characters/noah_smart.glb`

## Current code already present

- `scripts/teacher_model_loader.gd`: loads the GLB at the path above and retains the geometric fallback if missing or import fails.
- `scripts/teacher_actions.gd`: attempts to play available animation clips by name.
- `scripts/teacher_lip_sync.gd`: drives the jawOpen morph from the audio spectrum. This is amplitude-driven mouth movement, not phoneme-accurate Hindi lip-sync.
- `scripts/lesson_player.gd`: reads local JSON lesson events and can use an assigned AudioStream as its timeline clock.
- `scripts/board_writer.gd`: displays authored sample strokes. It does not convert arbitrary PDF pages into natural handwriting.

## Remaining model/animation work

After the GLB is placed in the project:
1. Import it in Godot and verify the actual node, skeleton, animation and morph-target names.
2. Confirm full-body framing, feet placement, camera scale, materials and Android memory use.
3. Map real available clips to idle, talk, walk, wave, think and other actions. Do not treat a generic confident-talk clip as a true point-to-board or write-on-board animation.
4. Add a marker attachment to the hand and a verified marker-holding pose.
5. Build a board-writing controller that synchronizes hand movement with authored board strokes.
6. Add facial expression and named viseme control. Accurate audio lip-sync requires phoneme/viseme timing or an on-device audio-to-face model; a GLB does not generate this data itself.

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
