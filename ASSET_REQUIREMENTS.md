# Asset requirements and current status

## Active owner-supplied character: Business_Male_06.glb

The owner supplied the exact GLB file, which was structurally inspected.

Confirmed:
- glTF 2.0, 502,912 bytes.
- One skinned mesh; one skin with 81 joints.
- Humanoid body, hand/finger bones and facial/jaw bones.
- Jaw bone named `Bip01 MJaw`.
- Four embedded images and two materials.
- No baked animation clips.
- Required extensions: `EXT_meshopt_compression`, `EXT_texture_webp` and `KHR_mesh_quantization`.

Expected project path:
`res://assets/characters/teacher.glb`

The binary is not yet committed to the repository. Until it is placed at the expected path and successfully imported, the classroom keeps its geometric fallback teacher.

## Code prepared for this character

- `scripts/teacher_model_loader.gd`: loads `teacher.glb` and detects its Skeleton3D.
- `scripts/teacher_rig_controller.gd`: first-pass procedural Idle, Talk, Wave, Point, Write, Think and in-place Walk pose offsets.
- `scripts/teacher_actions.gd`: chooses baked clips when present, otherwise uses the procedural rig controller.
- `scripts/teacher_lip_sync.gd`: supports a `jawOpen` morph or the `Bip01 MJaw` bone for audio-amplitude jaw movement.
- `scripts/lesson_player.gd`: triggers teacher actions from timed lesson events.

Procedural bone rotations are initial estimates and need visual calibration. The model has no pre-baked motion clips.

## Required next checks

1. Confirm the target Godot 4 version imports the GLB's required Meshopt and WebP extensions. Convert the GLB if necessary.
2. Verify the imported skeleton and exact bone names in Godot.
3. Calibrate bone rotation axes and ranges for each pose.
4. Verify scale, orientation, textures and full-body camera framing.
5. Test jaw movement with voice audio. Current lip-sync is amplitude-driven, not phoneme-accurate Hindi viseme synchronization.
6. Add a marker prop/hand attachment and a timed board-writing stroke controller. The GLB does not contain a marker or writing animation.
7. Test Android rendering, memory and performance, then build and install an APK.

## Voice and lesson assets

Use local WAV or OGG recordings. Each lesson should include:
- Complete voice recording or numbered audio segments.
- Matching spoken script.
- Timing data for board actions, teacher gaze and gestures.
- Optional authored vector strokes for every written line or diagram.

A screenshot or flattened PDF does not contain original pen-stroke order. Showing a page and reconstructing natural handwriting are separate features.

## Constraints

- Free/open-source assets only; no paid APIs or recurring server dependency.
- Keep this project separate from BHARAT AI and Vajra/RAM.
- No successful Godot runtime test, Android performance test or APK export is claimed yet.
