# Lesson Script and Teacher Performance Format

A lesson is authored as JSON. Each event has a timestamp, spoken/subtitle text, an optional body action, and an optional facial expression. The teacher's expression is selected from the supported preset registry and blended by the face controller.

## Example

```json
{
  "events": [
    {
      "time": 0.0,
      "text": "नमस्ते! आज हम प्रकाश संश्लेषण पढ़ेंगे।",
      "action": "wave",
      "expression": "encouraging",
      "gaze": "camera",
      "gesture": "wave",
      "gesture_duration": 1.8
    },
    {
      "time": 3.2,
      "text": "पौधे सूर्य के प्रकाश की मदद से भोजन बनाते हैं।",
      "action": "talk",
      "expression": "friendly",
      "gesture": "open_palm"
    },
    {
      "time": 8.0,
      "text": "ध्यान से देखो, पत्तियों में क्या होता है?",
      "action": "point",
      "expression": "curious",
      "gesture": "point_board"
    },
    {
      "time": 12.0,
      "text": "अब इस प्रक्रिया को बोर्ड पर समझते हैं।",
      "action": "write",
      "expression": "focused"
    },
    {
      "time": 18.0,
      "text": "बहुत अच्छा! अब तुम बताओ।",
      "action": "talk",
      "expression": "encouraging"
    }
  ]
}
```

## Authored direction and event order

The lesson author supplies the directions. Playback does not invent gestures,
expressions, gaze, or teaching actions from the meaning of the spoken Hindi text.
Each event is an explicit instruction at a timestamp.

Events must be written in chronological order. Events may share a timestamp
when the author intentionally wants their directions to begin together. An
event with a timestamp earlier than the preceding event is rejected with a
validation message; playback never silently sorts the author's directions.

The current event fields include `time`, `text`, `board_text`, `action`, `gesture`, `gesture_duration`, `expression` (or `emotion`), `gaze`, and media fields documented below. `text` is the spoken/subtitle text; `board_text` independently replaces the writing on the 3D board.

## Explicit image and video events

The script author can explicitly show or hide local lesson media. The current
supported fields are:

- `media_type: "image"` with `media_path: "res://media/photo.png"`
- `media_type: "video"` with `media_path: "res://media/clip.ogv"`
- `media_type: "hide"` to close the currently displayed image/video

Media paths must point to existing local Godot resources under `res://` or
`user://`. Image resources must load as `Texture2D`; video resources must
load as a Godot `VideoStream`. Remote URLs are rejected. The image/video
surface is displayed in the classroom media area. Pause and resume pause/resume
the active video; stopping the lesson hides the media.

Example event:

```json
{
  "time": 24.0,
  "text": "इस फोटो में मुख्य भाग को ध्यान से देखो।",
  "action": "board",
  "expression": "focused",
  "gaze": "board",
  "media_type": "image",
  "media_path": "res://media/chapter/photo.png",
  "page_number": 12,
  "board_text": "पृष्ठ 12 — प्रकाश संश्लेषण के मुख्य चरण"
}
```

A later event can hide it:

```json
{
  "time": 39.0,
  "text": "अब वापस बोर्ड पर आते हैं।",
  "media_type": "hide"
}
```

The author still supplies the exact timestamps and directions. Automatic
web image search, automatic media download, circle/arrow annotation, and
precise video seek-to-timestamp controls are not included in this step.



## Page identity, separate board writing and classroom view

Every image/video event must include `page_number` as a positive integer. The
classroom displays that page number with the media so the script and lesson
author can identify the exact page. The app does not guess a page number from
visual content. The `text` field remains the teacher speech/subtitle; optional
`board_text` independently updates the 3D board and the split-screen board panel. The media is shown on the left and separate board writing on the right, so the teacher can explain a photo without writing over it.

The classroom has a `Teacher: ON/OFF` control. Turning the teacher off hides
the avatar and media split-screen, then frames the full 3D smart board; turning
it on restores the teacher camera and media view. A separate `पूरा बोर्ड`
control opens the board view. These are initial view controls, not yet a
complete physical whiteboard toolset or a fully verified device layout.

Example:

```json
{
  "time": 52.0,
  "text": "अब पृष्ठ 12 के चित्र को देखते हुए यह प्रक्रिया समझते हैं।",
  "media_type": "image",
  "media_path": "res://media/chapter/page_12.png",
  "page_number": 12,
  "board_text": "प्रकाश + जल + कार्बन डाइऑक्साइड → भोजन + ऑक्सीजन"
}
```


## Multiple photos placed anywhere on the 3D smart board

Use `board_media` when the author wants one or many images physically placed
on the 3D smart board. This is separate from `media_type: "image"`, which
continues to show a large side-panel image. Each `board_media` item requires:

- `path`: local `res://` or `user://` Texture2D image path.
- `page_number`: positive page number shown with that image.
- `x`, `y`, `width`, `height`: normalized board coordinates from 0 to 1.
- Optional `rotation`: degrees.

The origin `(0,0)` is the board top-left. `x` increases to the right and `y`
increases downward. Width and height set the image size. Add as many entries
as the board layout and device memory can reasonably handle. Every new
`board_media` array replaces the previous placed images; an empty array clears
them. Images are rendered on the 3D board, not over the side-panel photograph.

```json
{
  "time": 75.0,
  "text": "अब इन तीनों पेजों को साथ रखकर तुलना करते हैं।",
  "action": "board",
  "board_media": [
    {"path": "res://media/page_10.png", "page_number": 10, "x": 0.03, "y": 0.12, "width": 0.28, "height": 0.62},
    {"path": "res://media/page_11.png", "page_number": 11, "x": 0.36, "y": 0.12, "width": 0.28, "height": 0.62},
    {"path": "res://media/page_12.png", "page_number": 12, "x": 0.69, "y": 0.12, "width": 0.28, "height": 0.62, "rotation": 0}
  ]

  
}
```

The script author chooses every position, size, page number and rotation.
The app does not infer placement from image content. The number of photos is
not hard-coded, but actual practical capacity depends on available phone RAM
and GPU memory.

## Script-authored photo annotations

An image event can include an `annotations` array. Coordinates are normalized
from 0 to 1 relative to the classroom image panel. Every annotation requires
`type`, `x`, `y`, `width`, and `height`. The optional `color` accepts
`#RRGGBB` or `#RRGGBBAA`; `thickness` accepts 0–24; highlight `opacity`
accepts 0–1. The supported tools are `circle`, `arrow`, `underline`, and
`highlight`. A new image without annotations clears old marks; hiding media
also clears them. The script author chooses the exact marks and colours—no
automatic image interpretation or guessed pointing is performed.

```json
{
  "time": 24.0,
  "text": "लाल रंग वाले हिस्से को देखो।",
  "media_type": "image",
  "media_path": "res://media/chapter/photo.png",
  "annotations": [
    {"type": "circle", "x": 0.42, "y": 0.28, "width": 0.22, "height": 0.22, "color": "#ff3030", "thickness": 5},
    {"type": "arrow", "x": 0.12, "y": 0.45, "width": 0.28, "height": 0.25, "color": "#00aaff", "thickness": 4},
    {"type": "highlight", "x": 0.18, "y": 0.12, "width": 0.30, "height": 0.14, "color": "#ffff00", "opacity": 0.25},
    {"type": "underline", "x": 0.18, "y": 0.55, "width": 0.45, "height": 0.04, "color": "#00aa44"}
  ]
}
```

## Supported body actions

- `camera`, `neutral`, `board`, `point`, `talk`, `wave`, `think`, `write`, `walk`, `clear`

## Supported head gaze directions

- `camera`, `board`, `left`, `right`, `up`, `down`
- The optional `gaze` field moves the teacher head toward the authored direction with a smoothed transition. It remains active until another event changes it. `camera` returns the head toward the viewer.
- This is head-direction control only; independent eye-ball tracking is not claimed. The actual result depends on the imported skeleton axes and still requires visual/device calibration.

## Supported scripted gestures

- `none`, `idle`, `open_palm`, `emphasis`, `point_board`, `wave`, `write`, `think`, `talk`
- A gesture controls the teacher's body pose in preference to the event `action`. Board side effects remain independent: `action: "write"` still starts the board writer and `action: "clear"` still clears it even when a gesture is supplied. Gestures dispatch to an available imported animation clip or procedural fallback. `open_palm` and `emphasis` currently map to the confident/talk-with-gestures clip when available.
- Optional `gesture_duration` is a positive number of seconds (default: 1.5). When it expires, the teacher returns to the talk pose. Animation clip changes use a short crossfade; this is not yet a full body-part layered animation system.

## Supported facial expressions

- `neutral`, `friendly`, `happy`, `curious`, `thinking`, `serious`, `sad`, `surprised`
- `focused`, `encouraging`, `confused`, `disappointed`, `excited`, `laughing`, `gentle`

The optional `emotion` field is accepted as an alias for `expression`. If both are supplied, `expression` takes priority.

## Important limitations

- Expressions are preset blend-shape combinations, not a complete human emotion model.
- The lesson event currently changes the expression and optional head gaze when its timestamp is reached. It does not yet infer emotion or gaze from the Hindi meaning, punctuation, or voice prosody.
- Body actions and scripted gestures use imported GLB clips when a matching clip exists; some use procedural fallback. Gesture duration now returns the teacher to the talk pose after the authored interval. The clip transition uses a short crossfade, but independent upper/lower-body layers and smooth in/out pose blending still need implementation and device validation. Naturalness and bone-axis calibration still need visual/device validation.
- Speech text is not yet automatically converted into audio, Hindi phonemes, or accurate mouth timing. Viseme events still require authored timing and a separate audio stream.
- A lesson author must time events against the supplied audio when audio is used. The current event timeline uses seconds from lesson start/audio playback.
- The smart-board writer is still a sample graph renderer, not a general arbitrary-content drawing engine. Script-authored multi-photo placement is available separately through `board_media`.


## Offline AI classroom presentation

Offline AI answers are split into ordered, short display/speech segments by
`scripts/ai_lesson_segmenter.gd`. The segmenter removes basic Markdown heading
and bullet markers, keeps the generated text order, and limits each segment to
the configured character count. The classroom shows one segment on the board
and subtitle area, speaks it with Android Hindi TTS, then advances after the
TTS completion callback.

The current classroom applies a small set of presentation cues from visible
segment text: segments containing “उदाहरण” point toward the board; segments
containing “सार” or “निष्कर्ष” use an emphasis gesture; other segments use the
encouraging talk pose. These are simple keyword-based fallbacks, not semantic
emotion recognition or a fully authored motion script. Precise phoneme lip-sync
is not guaranteed because Android text-range callbacks are approximate.


## Imported PDF page library and board navigation

On Android, importing a PDF now renders each page sequentially, saves a local page image, and adds its page number and dimensions to the persistent page library. The old fixed 40-page PDF rejection is removed. The classroom page controls browse the imported library one page at a time; this avoids loading every high-resolution page texture into phone GPU memory at once. The saved library can contain pages from multiple imported PDFs. PDF source size and total page count are not given a fixed application cap in this flow, but actual available phone storage, Android PDF rendering limits, and processing time still apply. Imported page images are kept in app-private user storage and can be used by board_media with their user://imported_pages/... paths.
