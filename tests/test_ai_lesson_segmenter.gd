extends SceneTree

const Segmenter = preload("res://scripts/ai_lesson_segmenter.gd")

func _initialize() -> void:
	var segments: PackedStringArray = Segmenter.split_into_segments("## परिचय\nयह पहला वाक्य है।\n\nउदाहरण\nयह दूसरा हिस्सा है।", 80)
	assert(segments.size() == 2, "Paragraphs should become ordered teaching segments.")
	assert(segments[0].contains("परिचय") and segments[0].contains("पहला वाक्य"), "First segment content/order changed.")
	assert(segments[1].contains("उदाहरण") and segments[1].contains("दूसरा हिस्सा"), "Second segment content/order changed.")
	var long_text := "शब्द ".repeat(90)
	var long_segments: PackedStringArray = Segmenter.split_into_segments(long_text, 80)
	assert(long_segments.size() > 1, "Long content must be split.")
	for segment in long_segments:
		assert(segment.length() <= 80, "Segment exceeded configured character limit.")
	assert(Segmenter.split_into_segments("कुछ भी", 20).is_empty(), "Too-small limit should return no segments.")
	print("AI lesson segmenter tests passed.")
	quit()
