# Business_Male_06 teacher model

The owner supplied `Business_Male_06.glb`; the exact uploaded binary was inspected.

## Confirmed GLB structure
- glTF 2.0; 502,912 bytes (about 491 KiB).
- One skinned mesh and one skin with 81 joints.
- Humanoid body, both hands and finger joints.
- Face/jaw bones, including `Bip01 MJaw`.
- Four embedded images and two materials.
- Zero baked animation clips.
- Required extensions: `EXT_meshopt_compression`, `EXT_texture_webp`, and `KHR_mesh_quantization`.

## Required project location
Place the exact supplied file at:

`assets/characters/teacher.glb`

The repository loader is configured for that exact path. The GLB binary itself has not yet been committed, so the loader will continue showing the geometric fallback until the file is present.

## Runtime integration
- `scripts/teacher_model_loader.gd` loads the GLB and detects its Skeleton3D.
- `scripts/teacher_rig_controller.gd` contains first-pass procedural Idle, Talk, Wave, Point, Write, Think and Walk pose offsets for the named Bip01 bones.
- `scripts/teacher_actions.gd` uses authored clips if available and otherwise calls the procedural controller.
- `scripts/teacher_lip_sync.gd` can drive the jaw bone from audio amplitude when no `jawOpen` morph exists.
- `scripts/lesson_player.gd` triggers teacher actions from timed lesson events.

## Validation still required
- Import the GLB in the target Godot 4 version. The file declares required Meshopt and WebP extensions; compatibility must be confirmed in the editor.
- Calibrate local bone rotation axes and ranges visually. Procedural pose angles are first-pass estimates, not verified animation data.
- Verify scale, facing direction, materials, skeleton motion and jaw movement in the classroom scene.
- Test Android performance and export an APK.

No Godot import/runtime test or APK build is claimed.
