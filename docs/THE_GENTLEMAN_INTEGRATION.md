# The Gentleman — selected teacher asset

The owner supplied `The_Gentleman_260anims.zip`. The archive was inspected directly.
The original download is kept unchanged by the owner; do not overwrite it.

## Confirmed from the supplied GLB and archive metadata

- GLB 2.0, 32,897,436 bytes (about 31.4 MiB).
- One skinned mesh, one skin, 71 scene nodes and 260 embedded animation clips.
- The supplied rig description lists a 69-bone game rig.
- 34 morph targets, including `eyeBlinkLeft`, `eyeBlinkRight`, `jawOpen`, smile/frown shapes and 14 viseme shapes.
- 23 materials, 15 embedded textures.
- 62,382 triangles, according to the included README.
- Coordinate convention: +Y up; character faces +Z; dimensions in metres.
- The included license says the character is derived from MakeHuman and released under CC0 1.0. It separately notes CMU motion-capture-derived clips and their non-resale restriction.

## Teacher-relevant authored clips confirmed in the archive

- `Idle`, `Walk`, `Talk`, `Talk with gestures`, `Wave`
- `Write on the board`, `Point at the board`
- `Laugh`, `Laugh hard`, `Cry`, `Clap`, `Cheer`
- There is no clip named `Think` in the supplied README's animation inventory. The existing procedural fallback is retained for that action.

## Project import path

Copy the extracted file:

`The_Gentleman/The_Gentleman.glb`

to:

`assets/characters/teacher.glb`

Keep the file name and folder path exact. Do not commit the props unless a later lesson feature needs them.

## Integration changes in this branch

- Teacher action aliases now match the exact authored clip names `Write on the board` and `Point at the board`.
- Talk, wave, walk and idle prefer the authored GLB clips.
- Think continues to use the procedural fallback because no matching authored Think clip was found.
- The model loader now reports imported skeleton and animation counts instead of incorrectly claiming no baked clips are expected.

## Not yet verified

- The GLB has not been imported in Godot in this environment.
- The 260 clips have not been visually played in Godot.
- Android/Vivo performance, blendshape playback, materials and export are not tested.
- Audio lip sync is still amplitude-driven jaw movement; the presence of viseme shapes does not automatically make Hindi phoneme lip sync work.
- The binary GLB is present in this GitHub branch at the import path above.


## Classroom presentation and face animation update

- The main classroom now loads the Gentleman GLB as its visible teacher and keeps the geometric placeholder hidden as a fallback.
- The camera is automatically framed for a classroom-video close-up, targeting the face, shoulders and upper chest.
- Visible animation-test controls were removed from the main classroom; a subtitle overlay remains for lesson text.
- `TeacherFaceController` drives the confirmed `eyeBlinkLeft` and `eyeBlinkRight` blend shapes with randomized natural intervals.
- CI now checks both eye-blink morph targets and smoke-tests the actual main classroom scene as well as the avatar demo scene.

## Remaining limitations

- Automatic blinking is implemented in code but still needs visual confirmation on the Android device.
- Smile, frown and other emotional expression controls are not yet connected.
- Existing audio lip sync is still amplitude-driven jaw movement, not Hindi phoneme/viseme-accurate synchronization.
- Godot headless CI is not an Android APK build and does not prove phone performance, framing or visual quality.
