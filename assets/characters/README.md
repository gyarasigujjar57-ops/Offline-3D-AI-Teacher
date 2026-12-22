# The Gentleman teacher model

The selected source asset is **The Gentleman** from the user's supplied archive.

## Verified source file identity

- GLB 2.0
- File size: 32,897,436 bytes
- SHA-256: `a6d2aba8896e2b8e3d34df9c89ad34fdc7c565ad46fad00f58be2f96e632b916`
- 260 embedded animation clips
- 34 morph targets
- 15 embedded textures
- One skinned mesh and one skin

## Get the model without compression

The original, uncompressed GLB is published as the `teacher-v1` GitHub Release asset. From a machine or Android Termux environment with `bash`, `curl`, and `sha256sum` (or `shasum`) available, run from the repository root:

```sh
bash tools/download_teacher_model.sh
```

The script downloads the Release asset, checks its exact byte size and SHA-256, and only then installs it at:

`assets/characters/teacher.glb`

It does not recompress or modify the GLB.

Direct source asset:
https://github.com/gyarasigujjar57-ops/Offline-3D-AI-Teacher/releases/download/teacher-v1/The_Gentleman.glb

## Important status

The script is committed, but the GLB binary is still not committed to this Git branch. The download helper has not yet been executed in Godot or on the user's phone. After the model is present at the path above, open the project in Godot 4 and verify import, animation playback, morph targets, materials, Android performance and APK export.

## License

Keep the original archive's `LICENSE.txt` and `README.txt` beside the asset when distributing it. The supplied license identifies the character as CC0 1.0 and separately notes restrictions for resale of CMU motion-capture-derived clips.
