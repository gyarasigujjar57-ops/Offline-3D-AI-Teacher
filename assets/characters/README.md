# The Gentleman teacher model

The selected source asset is **The Gentleman** from the user's supplied archive.

## Required project location

Extract `The_Gentleman/The_Gentleman.glb` from `The_Gentleman_260anims.zip` and place it at:

`assets/characters/teacher.glb`

## Verified source file identity

- GLB 2.0
- File size: 32,897,436 bytes
- SHA-256: `a6d2aba8896e2b8e3d34df9c89ad34fdc7c565ad46fad00f58be2f96e632b916`
- 260 embedded animation clips
- 34 morph targets
- 15 embedded textures
- One skinned mesh and one skin

Verify after copying:

```sh
sha256sum assets/characters/teacher.glb
```

Expected SHA-256:

```
a6d2aba8896e2b8e3d34df9c89ad34fdc7c565ad46fad00f58be2f96e632b916
```

## Binary upload status

The current GitHub connection supports text-file writes but does not expose a binary-file upload or Git LFS transfer action. Therefore, this README is **not** proof that the GLB is committed. The actual binary still needs to be copied to the path above.

## Validation still required

Import in Godot 4, play the clips, test morph targets and materials, then test Android performance and APK export. None of those runtime checks are claimed as completed.

## License

Keep the original archive's `LICENSE.txt` and `README.txt` beside the asset. The supplied license identifies the character as CC0 1.0 and separately notes restrictions for resale of CMU motion-capture-derived clips.
