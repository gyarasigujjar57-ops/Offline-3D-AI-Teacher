# Avatar Studio character integration

## Selected upstream source
- Project: https://github.com/memoriesrohit/avatar-studio
- Browser editor/exporter: https://memoriesrohit.github.io/avatar-studio/
- Export format for this Godot project: GLB
- Character source: Microsoft Rocketbox Avatar Library (MIT; retain upstream copyright and third-party notices).
- Avatar Studio application code: MIT.

## Important architecture decision
Avatar Studio is a browser-based Three.js character editor. It is the source/export tool, not a Godot runtime dependency. Do not copy its Three.js editor into the Android APK. Export the selected character as a GLB, then import that GLB as a Godot resource.

## Required asset placement
The exported character should be placed at:
`res://assets/characters/teacher.glb`

Until that file is supplied and verified, the existing Noah-specific loader and geometric fallback remain unchanged. Do not claim that a character is installed just because this source repository has been selected.

## Character selection and export
Recommended starting character: Noah (male), with office-formal clothing. Export GLB with the desired outfit and neutral expression. The export is documented to include the skinned character, skeleton, 13 animation clips and 52 ARKit facial blendshapes.

## Integration checklist
1. Confirm the exported GLB exists and is a valid GLB 2.0 file.
2. Inspect node hierarchy, skeleton, animation names and morph target names.
3. Update the Godot loader to load `teacher.glb` and keep a safe fallback if import fails.
4. Map the exported animation names to the lesson actions.
5. Map jaw/mouth morph targets and implement audio-driven facial control. Accurate Hindi phoneme lip-sync still requires viseme timing or a suitable local speech-to-face pipeline.
6. Add a marker attachment and verify a hand pose that can hold it.
7. Synchronize hand movement with authored board strokes; the model source does not supply board-writing behavior.
8. Test import, materials, full-body framing, animation playback and memory use in Godot 4 Compatibility renderer on the target Android device.

## Current status
Source selected and documented. The GLB has not yet been exported into this repository. No Godot runtime or Android APK validation is claimed.

## License handling
Keep the upstream Avatar Studio MIT license and the Microsoft Rocketbox third-party copyright/notice file with any redistributed character asset. Review the exact notice in the upstream repository before packaging or publishing.
