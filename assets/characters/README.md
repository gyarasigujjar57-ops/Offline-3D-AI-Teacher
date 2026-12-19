# Teacher model asset

Copy the supplied, correctly renamed model to:

`assets/characters/noah_smart.glb`

Expected model facts from file inspection:
- GLB 2.0, about 12.9 MB
- One humanoid skin with 80 joints
- 13 embedded animation clips, including Idle, Walk, Wave and Talk
- 52 facial morph targets

The runtime loader will instantiate this model and start the `Idle` clip when Godot has imported the GLB successfully. If the file is absent or cannot be imported, the geometric placeholder remains visible.

Important: this model has not yet been imported or rendered in Godot on the target Android device. Scale, facing direction, material quality, animation playback and memory use still require runtime testing. The current loader only starts Idle; it does not yet implement speech-driven lip sync, board-writing gestures or calibrated teacher actions.

Check the model's licence before distributing the project.
