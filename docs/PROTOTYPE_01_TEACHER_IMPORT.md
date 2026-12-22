# Prototype 01 — Teacher Character Import

## Target project
- Repository: `gyarasigujjar57-ops/Offline-3D-AI-Teacher`
- Engine: Godot 4, Compatibility renderer
- Android target: Vivo Y31 5G, 6GB RAM
- Budget: ₹0; no paid API or Flow dependency

## Selected first character candidate
Use **Noah** from the public Avatar Studio project:
https://memoriesrohit.github.io/avatar-studio/

The upstream project describes Noah as one of its male Rocketbox characters and documents:
- A skinned GLB export with skeleton.
- 52 ARKit facial blend shapes.
- 13 motion clips, including idle, walk, wave, talk, confident talk and think.
- MIT-licensed code and Microsoft Rocketbox character/mocap assets; preserve the upstream third-party notice when redistributing.

This is a candidate selection, not a claim that the exported GLB has already been downloaded or runtime-tested in this project.

## Export steps on Android
1. Open the Avatar Studio link in Chrome.
2. Select the male character **Noah**.
3. Keep a simple formal outfit and neutral expression for the first test.
4. Use the site's GLB export option.
5. Save the downloaded GLB on the phone.
6. Upload/copy that exact file into this repository at:
   `assets/characters/teacher.glb`

Do not rename or replace any other project asset. Keep the source download unchanged as a backup.

## Compatibility work in this branch
- `scripts/teacher_actions.gd` now resolves imported animation names case-insensitively and supports the documented Avatar Studio clip names.
- Existing audio lip-sync code searches for the ARKit `jawOpen` blend shape first, then the existing Business_Male_06 jaw bone fallback.
- The existing procedural rig controller targets Business_Male_06 Bip01 bones. Noah's Mixamo/Rocketbox skeleton is not assumed to use those names; imported animation clips are preferred.

## Known gaps before calling the teacher functional
- The GLB still needs to be exported and added at the path above.
- Godot must import it successfully on the project version.
- Confirm animation names and facial blend-shape names from the actual exported file.
- Confirm jawOpen audio response visually; current system is amplitude-driven, not phoneme-accurate Hindi viseme sync.
- Pointing and board-writing hand contact are not supplied by the documented Noah motion set; these need a separate calibrated animation or procedural hand rig.
- Test a short lesson on the Vivo Y31 5G for FPS, memory use, temperature and export time.

## First acceptance test
1. Load the GLB in the classroom.
2. Confirm full-body model and materials.
3. Play idle, talk, wave, walk and think.
4. Play a short voice sample and verify jaw movement.
5. Confirm the Smart Board remains readable.
6. Run a 60-second 720p test render before attempting a 30-minute lesson.
