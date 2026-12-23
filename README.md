# Offline 3D AI Teacher

Standalone Android-first Godot project. This repository is separate from BHARAT AI and Vajra/RAM.

## Current prototype foundation
- Godot 4.5 project configured for the mobile Compatibility renderer.
- 3D classroom scene with a smart-board surface and upper-body teacher framing.
- Selected teacher asset: `assets/characters/teacher.glb` (The Gentleman GLB).
- Local JSON lesson timeline, imported teacher animation clips, eye-blink morph control, facial expression presets and timestamped viseme morph control.
- Lesson viseme timelines can use the audio playback clock, so authored mouth-shape timing pauses/resumes with the audio stream.
- Smart-board demo stroke reveal and clear operation.
- No cloud service or paid API is required by these local prototype systems.

## Teacher asset
The selected GLB is The Gentleman asset supplied for this project. The model validation workflow checks that the GLB imports, has a skeleton and mesh geometry, includes eye-blink morph targets, and contains the required animation clips. Keep the original asset's license and attribution files with any redistributed copy; confirm the exact license terms from those included files before publishing.

## Implemented scripts
- `scripts/teacher_model_loader.gd`: loads the selected teacher GLB.
- `scripts/teacher_actions.gd`: chooses imported animation clips and falls back to procedural actions.
- `scripts/teacher_face_controller.gd`: controls eye blinking and smooth expression presets; lesson events can select an expression.
- `scripts/test_session.gd`: configurable test-session question count and answer scoring core; it is not yet connected to a question generator or test UI.
- `docs/LESSON_SCRIPT_FORMAT.md`: supported script events, body actions, facial expressions, and current timing limitations.
- `scripts/teacher_lip_sync.gd`: controls verified `viseme_*` morph targets from manually supplied, timestamped viseme events; audio-amplitude fallback remains available.
- `scripts/lesson_player.gd`: validates and plays local JSON lesson timelines, including optional audio-clock viseme events.
- `addons/document_importer/teacher_voice.gd` and the Android plugin: expose Android system Hindi Text-to-Speech for a basic voice test. Hindi voice availability depends on the TTS engine and installed voice data on the device.
- `scripts/board_writer.gd`: draws a sample graph progressively and clears its strokes.
- `scripts/offline_teacher_brain.gd`: offline text retrieval helper; ranks relevant supplied lesson paragraphs. It is not a generative AI model and does not replace a language model.

## Known limitations / not yet completed
- Viseme events must currently be authored and supplied with a separate audio stream. The Android system TTS bridge is a basic Hindi voice test only; it is not yet connected to the 3D classroom audio/viseme timeline. Hindi voice availability and offline behavior depend on the device TTS engine and installed voice data. There is no automatic speech-to-viseme alignment or speech recognition. The timeline controller is not proof of phoneme-accurate Hindi pronunciation.
- Board writing currently draws one authored sample graph. It does not yet render arbitrary maps, photos, diagrams, videos, or 3D teaching assets.
- Offline retrieval only finds relevant text already supplied by the user. It does not independently understand every textbook or generate reliable answers from general knowledge.
- Android document-import bridge source includes SAF file selection, PDF page rendering, and bundled ML Kit Latin/Devanagari OCR. Its Debug/Release AARs compile in CI. APK export and physical-device OCR testing remain unverified.
- Speech recognition, adaptive assessment, complete navigation UI, APK installation, and Vivo Y31 5G device testing remain incomplete. The Android TTS bridge has not yet been verified on a physical device.
- Godot CI smoke tests verify headless scene startup, not visual quality or real-device performance.

## Run
Open this folder in Godot 4.5 and run `res://scenes/main.tscn`. Android export requires the compiled plugin AARs, a configured Godot Android build template, Android SDK/JDK, and an Android export preset. The CI workflow builds the plugin AARs and commits them to the prototype branch.
