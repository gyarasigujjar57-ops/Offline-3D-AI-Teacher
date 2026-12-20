# Noah Smart + audio lip-sync integration

## What has been added
- `scripts/teacher_lip_sync.gd`: an audio-spectrum-driven controller that animates Noah's `jawOpen` blendshape.
- `scripts/lesson_player.gd`: creates and binds the controller when the loaded scene contains a node named `NoahSmartTeacher`.
- Lesson audio can be assigned in code with `LessonPlayer.set_voice_stream(your_audio_stream)`.
- A lesson JSON may optionally include an `audio` resource path, for example `"audio": "res://lessons/audio/chapter_01.ogg"`, alongside its existing `events` array. The audio and event times should refer to the same lesson timeline.

## Required model file
The loader expects `res://assets/characters/noah_smart.glb`. The uploaded file was confirmed to be GLB 2.0, but the binary asset has not been committed to GitHub in this change. Place/commit it at the exact path before running the project.

## Accuracy boundary
This first implementation responds to the voice's frequency-band energy and opens/closes the jaw. It is not phoneme-accurate lip-sync and cannot reliably form each Hindi syllable or viseme. For that, the speech generation pipeline must provide phoneme/viseme timestamps, or an on-device speech analysis component must generate them.

## Validation status
The source files have been committed, but no Godot editor import, parser/runtime test, visual playback test or Android APK build has been run. Do not treat the feature as verified on-device until those tests pass.
