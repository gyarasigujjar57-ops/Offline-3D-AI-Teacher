# Asset requirements

This project currently uses a procedural geometric teacher placeholder. The following real assets are still required.

## 1. Human teacher model
Provide one GLB model with:
- A humanoid skeleton/armature and skin weights.
- Rigged head, jaw, eyes, shoulders, elbows, wrists, hips, knees and ankles.
- Neutral standing pose, facing the camera.
- Realistic but Android-optimized materials and textures.
- A license that permits use and redistribution in this project.

## 2. Animation clips
Preferred clips, authored for the same skeleton:
- Idle standing with subtle breathing.
- Turn head toward camera and toward board.
- Point toward the board with either hand.
- Explain with restrained hand gestures.
- Write on a board while standing in the fixed teaching position.
- Return to neutral pose.

## 3. Recorded voice
Provide audio files in WAV or OGG format. For each lesson, include:
- One complete recording, or short numbered audio segments.
- A matching lesson script with the exact spoken words.
- Timing notes for when each board action should happen.

## 4. Lesson board content
For natural handwriting animation, provide either vector paths / ordered stroke points for each written item, or a manually authored stroke sequence with coordinates and timing.

A screenshot or flattened PDF page alone does not contain pen-stroke order. It can be shown as a page, but it cannot automatically be reconstructed into authentic handwriting without a separate conversion/authoring process.

## 5. What is not needed yet
Do not upload Aadhaar, PAN, passwords, personal identity documents or other sensitive records as sample assets. Use non-sensitive sample lesson material only.

## Current limitation
No realistic teacher model, animation pack, voice recordings, PDF import, OCR pipeline, lip-sync system or Android APK is included yet. These are pending implementation and testing tasks, not completed features.
