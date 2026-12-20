# Teacher asset decision

## Selected source: Avatar Studio

Repository: https://github.com/memoriesrohit/avatar-studio
Live exporter: https://memoriesrohit.github.io/avatar-studio/

Why this is the best fit for this Godot Android project:
- Exports a standard GLB intended for Godot as well as Blender, Unity and Unreal.
- Includes full-body skinned humanoids, skeleton, detailed face/skin/hair/clothing textures.
- Includes 52 Apple ARKit facial blendshapes and natural blinking.
- Includes 13 motion-captured clips: Idle, Walk, Wave, Talk, Confident Talk, Argue, Cheer, Laugh, Drink, Clap, Think, Shrug and Phone.
- Provides male character choices and outfit recolouring in the browser.
- The repository identifies MIT licensing for its code and includes third-party notices; verify the exact asset notice before redistributing an exported character.

## Why not use Rocketbox Three.js as the first import

Source: https://github.com/ch-bas/rocketbox-threejs

Rocketbox has a larger library (115 characters), explicit ARKit blendshapes and visemes, and 25 shared animation clips. It is technically richer facially, but its published loader is for Three.js and its optimized GLBs use meshopt/WebP extensions. That is not a verified drop-in path for this project's Godot Compatibility renderer or Android target. Keep it as a later candidate if a conversion/import test proves reliable.

## Existing project status checked on main

The project already contains:
- `scripts/teacher_model_loader.gd` — expects `res://assets/characters/noah_smart.glb`.
- `scripts/teacher_actions.gd` — attempts to play named clips such as Idle, Talk, Wave, Confident and Think.
- `scripts/teacher_lip_sync.gd` — drives `jawOpen` from audio amplitude. This is not phoneme-accurate lip-sync.
- `scripts/lesson_player.gd` — local JSON event timeline and optional AudioStream clock.
- `scripts/board_writer.gd` — authored demo strokes, not automatic PDF-to-handwriting conversion.

The owner-provided Noah Smart GLB was previously structurally inspected outside this repository: it was reported to contain 13 animation clips and 52 facial morph targets, including `jawOpen`. The binary is not currently committed at the loader's expected path. Do not assume it is present until the file is added and Godot imports it successfully.

## Implementation work still required

1. Add the selected/owner-approved GLB at `assets/characters/noah_smart.glb` (or update the loader path to the chosen export).
2. Verify actual node, skeleton, animation and morph-target names after Godot import.
3. Replace guessed animation calls with a capability-based animation map; never label Confident as a real pointing or writing clip.
4. Add a face controller for expressions and named visemes where the model supports them.
5. Keep amplitude jaw movement as a fallback only. Accurate Hindi lip-sync needs phoneme/viseme timing or an on-device audio-to-face model; the GLB alone cannot provide it.
6. Add a marker/hand attachment and a real board-writing animation or a procedural hand-to-stroke controller. The current model clips do not include a verified board-writing action.
7. Connect lesson events to board strokes, teacher gaze, pointing, facial expression and audio timing.
8. Test import, animation, frame rate, memory and touch behaviour on the target Android device before claiming APK readiness.

## Constraints

- Free/open-source assets only; no paid download or paid API dependency.
- Keep this project separate from BHARAT AI and Vajra/RAM.
- No claim of Android compatibility or finished APK until a real device test passes.
