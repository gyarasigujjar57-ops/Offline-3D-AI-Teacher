extends SceneTree

const MediaValidator = preload("res://scripts/lesson_media_validator.gd")

func _initialize() -> void:
	var plain_event := {"time": 0.0, "text": "आज का पाठ शुरू।"}
	assert(bool(MediaValidator.validate_event(plain_event).ok), "Events without media must remain valid.")

	var hide_event := {"time": 1.0, "text": "अब फोटो हटाओ।", "media_type": "hide"}
	assert(bool(MediaValidator.validate_event(hide_event).ok), "Explicit media hide must be valid.")

	var unknown_type := {"media_type": "audio", "media_path": "res://audio.ogg"}
	assert(not bool(MediaValidator.validate_event(unknown_type).ok), "Unknown media types must be rejected.")

	var missing_path := {"media_type": "image"}
	assert(not bool(MediaValidator.validate_event(missing_path).ok), "Image without path must be rejected.")

	var missing_type := {"media_path": "res://photo.png"}
	assert(not bool(MediaValidator.validate_event(missing_type).ok), "Path without media type must be rejected.")

	var remote_path := {"media_type": "image", "media_path": "https://example.com/photo.png"}
	assert(not bool(MediaValidator.validate_event(remote_path).ok), "Remote media paths must be rejected.")

	var nonexistent := {"media_type": "video", "media_path": "res://missing_lesson_video.ogv"}
	assert(not bool(MediaValidator.validate_event(nonexistent).ok), "Missing local media must be rejected.")

	var bad_caption := {"media_type": "hide", "media_caption": 42}
	assert(not bool(MediaValidator.validate_event(bad_caption).ok), "Media caption must be text.")

	print("PASS: explicit lesson image/video directive validation.")
	quit(0)
