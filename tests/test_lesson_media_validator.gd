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

	var valid_marks := [
		{"type": "circle", "x": 0.20, "y": 0.15, "width": 0.25, "height": 0.25, "color": "#ff3030"},
		{"type": "arrow", "x": 0.10, "y": 0.80, "width": 0.30, "height": 0.10, "color": "#00aaff", "thickness": 5.0},
		{"type": "underline", "x": 0.15, "y": 0.60, "width": 0.45, "height": 0.05, "color": "#ffff00"},
		{"type": "highlight", "x": 0.50, "y": 0.20, "width": 0.30, "height": 0.25, "color": "#00ff00", "opacity": 0.25}
	]
	assert(bool(MediaValidator.validate_annotations(valid_marks).ok), "Circle, arrow, underline, highlight and custom colours should validate.")
	assert(not bool(MediaValidator.validate_annotations([{"type": "star", "x": 0.1, "y": 0.1, "width": 0.2, "height": 0.2}]).ok), "Unknown annotation tools must be rejected.")
	assert(not bool(MediaValidator.validate_annotations([{"type": "circle", "x": 0.9, "y": 0.1, "width": 0.2, "height": 0.2}]).ok), "Annotations outside the image must be rejected.")
	assert(not bool(MediaValidator.validate_annotations([{"type": "circle", "x": 0.1, "y": 0.1, "width": 0.2, "height": 0.2, "color": "red"}]).ok), "Invalid colour strings must be rejected.")
	assert(not bool(MediaValidator.validate_event({"media_type": "image", "media_path": "res://missing_page.png"}).ok), "Image events without page numbers must be rejected.")
	assert(not bool(MediaValidator.validate_event({"media_type": "video", "media_path": "res://missing_video_page.ogv"}).ok), "Video events without page numbers must be rejected.")
	assert(bool(MediaValidator.validate_event({"media_type": "hide", "page_number": 3, "board_text": "मुख्य चित्र"}).ok), "Positive page numbers and string board text should validate.")
	assert(not bool(MediaValidator.validate_event({"media_type": "hide", "page_number": 0}).ok), "Page number must be a positive integer.")
	assert(not bool(MediaValidator.validate_event({"media_type": "hide", "page_number": "तीन"}).ok), "Page number must be numeric integer.")
	assert(not bool(MediaValidator.validate_event({"media_type": "hide", "board_text": 12}).ok), "Board text must be a string.")
	assert(not bool(MediaValidator.validate_board_media("not-an-array").ok), "Board media must be an array.")
	assert(not bool(MediaValidator.validate_board_media([{"path": "res://missing.png", "x": 0.1, "y": 0.1, "width": 0.2, "height": 0.2, "page_number": 1}]).ok), "Missing board photo files must be rejected.")
	var missing_board_page := MediaValidator.validate_board_media([{"path": "res://missing.png", "x": 0.1, "y": 0.1, "width": 0.2, "height": 0.2}])
	assert(not bool(missing_board_page.ok) and str(missing_board_page.error).contains("page_number"), "Missing board page number must be reported before file lookup.")
	var invalid_board_bounds := MediaValidator.validate_board_media([{"path": "res://missing.png", "x": 0.9, "y": 0.1, "width": 0.2, "height": 0.2, "page_number": 4}])
	assert(not bool(invalid_board_bounds.ok) and str(invalid_board_bounds.error).contains("boundary"), "Board photo placement bounds must be validated before file lookup.")
	assert(not bool(MediaValidator.validate_event({"time": 1, "text": "बोर्ड पर फोटो", "board_media": {}}).ok), "Malformed board_media event must be rejected.")
	var test_page := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	test_page.fill(Color.WHITE)
	assert(test_page.save_png("user://test_board_page.png") == OK, "Test PDF page image must be writable.")
	var user_page_item := {"path": "user://test_board_page.png", "page_number": 7, "x": 0.1, "y": 0.1, "width": 0.3, "height": 0.5}
	assert(bool(MediaValidator.validate_board_media([user_page_item]).ok), "Imported user-storage PDF page images must validate.")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_board_page.png"))
	print("PASS: explicit lesson image/video directive validation and annotation.")
	quit(0)
