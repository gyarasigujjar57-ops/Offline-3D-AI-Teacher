# Offline 3D AI Teacher

A standalone Android-first, offline teaching-studio project. This repository is separate from DRS Study World, BHARAT AI and Vajra/RAM.

## Current foundation
- Godot 4 project configured for the mobile-compatible Compatibility renderer.
- Fixed studio room, camera, large digital board and assembled teacher placeholder.
- GLB loader expects the teacher asset at `res://assets/characters/teacher.glb`.
- No network service, cloud API or paid API is required by this foundation.

## Business_Male_06 character integration status
The user supplied `Business_Male_06.glb`. Structural inspection of that exact file found:
- glTF 2.0, approximately 492 KB.
- One skinned mesh and one skin with 81 joints.
- Face/jaw and finger bones are present, including `Bip01 MJaw`.
- Four embedded images and two materials.
- **Zero baked animation clips.**
- The file requires `EXT_meshopt_compression`, `EXT_texture_webp` and `KHR_mesh_quantization`.

The asset is not yet committed to this repository. Place the exact supplied file at:
`assets/characters/teacher.glb`

The loader and procedural rig controller are prepared for this path. The first-pass procedural actions are Idle, Talk, Wave, Point, Write, Think and Walk. Their bone-axis values still need visual calibration in Godot; no Godot import, runtime, Android performance or APK test is claimed.

## Open the project
1. Import this repository folder as a Godot 4 project.
2. Ensure the character file is at `assets/characters/teacher.glb`.
3. Run the main scene and visually calibrate the procedural pose offsets.

Main scene: `res://scenes/main.tscn`

## Important limitations
- Procedural Talk movement is a fallback. Audio-driven jaw movement is amplitude-based, not phoneme-accurate Hindi lip-sync.
- Board writing needs a marker prop and a timed hand/board stroke system; this GLB does not contain a marker or writing animation.
- Walk is an in-place procedural gait. It does not yet navigate the teacher around the classroom.
- The model's required glTF extensions must be accepted by the installed Godot 4 version; this has not yet been runtime-tested.
- No Android APK build or device test is claimed.

## Existing prototype systems
- `scripts/teacher_model_loader.gd`: loads `assets/characters/teacher.glb`.
- `scripts/teacher_rig_controller.gd`: procedural skeleton pose controller for the Business_Male_06 bone names.
- `scripts/teacher_actions.gd`: selects imported clips when available, otherwise uses procedural actions.
- `scripts/lesson_player.gd`: local JSON lesson timeline and timed events.
- `scripts/teacher_lip_sync.gd`: audio-amplitude jaw movement using either a jaw morph or jaw bone.
- `scripts/board_writer.gd`: authored sample stroke reveal, not handwriting recognition.

## License
The uploaded GLB metadata identifies Microsoft MIT licensing. Preserve the included copyright/license notice when redistributing the asset. Review all third-party notices for other project assets.
