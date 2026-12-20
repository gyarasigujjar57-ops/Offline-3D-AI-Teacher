# Noah Smart teacher model

The owner-provided file was inspected as a GLB 2.0 binary.

## Confirmed structure
- File size: 12,909,748 bytes (about 12.3 MiB).
- 12 glTF meshes.
- 80 joints in the Rig skin.
- 13 animation clips: Idle, Walk, Wave, Talk, Confident, Argue, Cheer, Laugh, Drink, Clap, Think, Shrug and Phone.
- Four meshes expose 52 facial morph targets each.
- Morph targets include jawOpen, mouthClose, mouthFunnel, mouthPucker, eyeBlinkLeft and eyeBlinkRight.

## Required project location
Copy the owner's file into this repository as:

assets/characters/noah_smart.glb

The original upload is named noah_smart.com; its binary header confirms that it is a GLB 2.0 file. Rename the copy to the .glb filename above when placing it in the project.

## Runtime integration
- scripts/teacher_model_loader.gd loads the model at the exact path above and keeps the placeholder visible if the asset is absent or import fails.
- scripts/teacher_lip_sync.gd reads the teacher audio bus spectrum and drives the jawOpen morph while the lesson audio plays.
- scripts/lesson_player.gd binds the lip-sync controller to the loaded Noah model and accepts a local AudioStream through set_voice_stream() or an optional audio path in the lesson JSON.

## Important limitations
The lip-sync implementation is amplitude-driven jaw movement. It is a functional first-pass mouth-opening response to audio, not phoneme-accurate Hindi viseme recognition. It does not yet distinguish sounds such as aa, ee, oo, m, p and f. Accurate phoneme-level synchronization needs phoneme/viseme timing from the speech engine or a separate on-device speech-analysis pipeline.

No Godot import, runtime, visual animation or Android device test has been completed. The GLB binary is not yet committed to this repository; the owner must place it at the path above before the loader can use it.
