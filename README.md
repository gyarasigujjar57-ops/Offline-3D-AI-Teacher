# Offline 3D AI Teacher

Standalone Android-first Godot project. This repository is separate from BHARAT AI and Vajra/RAM.

## Current prototype foundation
- Godot 4.5 project configured for the mobile Compatibility renderer.
- 3D classroom scene with a smart-board surface and upper-body teacher framing.
- Selected teacher asset: `assets/characters/teacher.glb` (The Gentleman GLB).
- Local JSON lesson timeline, imported teacher animation clips, eye-blink morph control, and audio-amplitude jaw movement.
- Smart-board demo stroke reveal and clear operation.
- No cloud service or paid API is required by these local prototype systems.

## Teacher asset
The selected GLB is The Gentleman asset supplied for this project. The model validation workflow checks that the GLB imports, has a skeleton and mesh geometry, includes eye-blink morph targets, and contains the required animation clips. Keep the original asset's license and attribution files with any redistributed copy; confirm the exact license terms from those included files before publishing.

## Implemented scripts
- `scripts/teacher_model_loader.gd`: loads the selected teacher GLB.
- `scripts/teacher_actions.gd`: chooses imported animation clips and falls back to procedural actions.
- `scripts/teacher_face_controller.gd`: controls eye-blink morphs.
- `scripts/teacher_lip_sync.gd`: audio-amplitude jaw movement. This is not phoneme-accurate Hindi viseme synchronization.
- `scripts/teacher_rig_controller.gd`: procedural rig fallback.
- `scripts/lesson_player.gd`: validates and plays local JSON lesson timelines.
- `scripts/board_writer.gd`: draws a sample graph progressively and clears its strokes.
- `scripts/offline_teacher_brain.gd`: offline text retrieval helper; ranks relevant supplied lesson paragraphs. It is not a generative AI model and does not replace a language model.

## Known limitations / not yet completed
- Board writing currently draws one authored sample graph. It does not yet render arbitrary maps, photos, diagrams, videos, or 3D teaching assets.
- The lesson player can play a supplied audio stream, but no Hindi TTS engine or phoneme-level viseme pipeline is integrated.
- Offline retrieval only finds relevant text already supplied by the user. It does not independently understand every textbook or generate reliable answers from general knowledge.
- Android document-import bridge source now includes SAF file selection, PDF page rendering, and bundled ML Kit Latin/Devanagari OCR. Its Debug/Release AARs compile in CI. However, the AARs still need to be packaged into a Godot Android export and tested on a physical device; end-to-end OCR is not yet verified.
- No speech recognition, adaptive assessment, complete navigation UI, APK installation, or Vivo Y31 5G device test is claimed.
- Godot CI smoke tests verify headless scene startup, not visual quality or real-device performance.

## Run
Open this folder in Godot 4.5 and run `res://scenes/main.tscn`. Android export requires the compiled plugin AARs, a configured Godot Android build template, Android SDK/JDK, and an Android export preset. The CI workflow builds the plugin AARs and commits them to the prototype branch.
