# Teacher asset decision

## Current owner-supplied candidate: Business_Male_06.glb

The project is now being prepared for the exact GLB supplied by the owner, rather than assuming the earlier Noah Smart model is installed.

### Confirmed from the uploaded binary
- glTF 2.0, 502,912 bytes.
- One skinned mesh with an 81-joint skin.
- Humanoid body, hand/finger and facial/jaw bones.
- Includes the jaw bone named `Bip01 MJaw`.
- Four embedded images and two materials.
- Zero baked animation clips.
- Declares required extensions `EXT_meshopt_compression`, `EXT_texture_webp` and `KHR_mesh_quantization`.

### Current integration path
Place the supplied file at `assets/characters/teacher.glb`. The GLB binary has not yet been committed to the repository; the loader keeps the geometric fallback until that exact file is present.

## Procedural animation work added

- `scripts/teacher_rig_controller.gd`: first-pass procedural Idle, Talk, Wave, Point, Write, Think and in-place Walk poses using the model's Bip01 bone names.
- `scripts/teacher_actions.gd`: selects baked clips if present, otherwise uses the procedural rig controller.
- `scripts/teacher_lip_sync.gd`: supports either a `jawOpen` morph or the `Bip01 MJaw` jaw bone for amplitude-driven mouth movement.
- `scripts/lesson_player.gd`: connects timed lesson events to teacher actions.

These pose offsets are initial estimates. Bone-axis calibration, Godot import and visual checks are still required. Procedural pose code does not create authored motion-capture clips.

## Important limitations and next validation steps

1. Import the GLB in the target Godot 4 version. Its required Meshopt and WebP extensions must be supported or the file must be converted to a compatible GLB.
2. Calibrate each bone's local rotation axis and range in the actual imported scene.
3. Verify scale, facing direction, materials, full-body visibility and skeleton motion.
4. Verify the jaw-bone lip-sync response with lesson audio. The current method is amplitude-driven, not phoneme-accurate Hindi viseme sync.
5. Add a marker prop and calibrate a hand attachment; board writing needs a timed stroke/hand controller. The supplied GLB has no marker or writing clip.
6. Test Android frame rate, memory and rendering on the target phone, then export and install an APK.

## Previous candidate notes

Avatar Studio / Noah Smart was researched earlier as a possible model source. It is no longer the active candidate for this integration. Do not assume its 13 animation clips or 52 ARKit morph targets exist in Business_Male_06.

## Constraints

- Free/open-source assets only; no paid API or recurring service.
- Keep this project separate from BHARAT AI and Vajra/RAM.
- No claim of successful Godot import, Android compatibility or APK readiness until the relevant tests pass.
