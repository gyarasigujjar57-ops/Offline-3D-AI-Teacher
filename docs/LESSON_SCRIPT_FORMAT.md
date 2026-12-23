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
      "gesture": "wave"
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

## Supported body actions

- `camera`, `neutral`, `board`, `point`, `talk`, `wave`, `think`, `write`, `walk`, `clear`

## Supported scripted gestures

- `none`, `idle`, `open_palm`, `emphasis`, `point_board`, `wave`, `write`, `think`, `talk`
- A gesture takes priority over the event `action` for that event. Gestures dispatch to an available imported animation clip or procedural fallback. `open_palm` and `emphasis` currently map to the confident/talk-with-gestures clip when available.

## Supported facial expressions

- `neutral`, `friendly`, `happy`, `curious`, `thinking`, `serious`, `sad`, `surprised`
- `focused`, `encouraging`, `confused`, `disappointed`, `excited`, `laughing`, `gentle`

The optional `emotion` field is accepted as an alias for `expression`. If both are supplied, `expression` takes priority.

## Important limitations

- Expressions are preset blend-shape combinations, not a complete human emotion model.
- The lesson event currently changes the expression when its timestamp is reached. It does not yet infer emotion from the Hindi meaning, punctuation, or voice prosody.
- Body actions and scripted gestures use imported GLB clips when a matching clip exists; some use procedural fallback. Gesture timing is event-triggered, not yet blended through a dedicated gesture-duration scheduler. Naturalness and bone-axis calibration still need visual/device validation.
- Speech text is not yet automatically converted into audio, Hindi phonemes, or accurate mouth timing. Viseme events still require authored timing and a separate audio stream.
- A lesson author must time events against the supplied audio when audio is used. The current event timeline uses seconds from lesson start/audio playback.
- The smart-board writer is still a sample graph renderer, not a general arbitrary-content drawing engine.
