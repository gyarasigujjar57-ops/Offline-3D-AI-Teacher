extends SceneTree

const TimelineValidator = preload("res://scripts/lesson_timeline_validator.gd")

func _initialize() -> void:
	var ordered := [
		{"time": 0.0, "text": "पहला निर्देश"},
		{"time": 4.0, "text": "दूसरा निर्देश"},
		{"time": 4.0, "text": "इसी समय का दूसरा निर्देश"},
		{"time": 12.5, "text": "तीसरा निर्देश"}
	]
	var valid_result: Dictionary = TimelineValidator.validate_event_order(ordered)
	assert(bool(valid_result.ok), "A correctly ordered authored timeline must pass.")

	var reversed := [
		{"time": 0.0, "text": "पहला निर्देश"},
		{"time": 8.0, "text": "दूसरा निर्देश"},
		{"time": 5.0, "text": "समय पीछे चला गया"}
	]
	var invalid_result: Dictionary = TimelineValidator.validate_event_order(reversed)
	assert(not bool(invalid_result.ok), "Out-of-order teacher directions must be rejected.")
	assert(str(invalid_result.error).contains("order sahi karo"), "Validation should explain how to fix order.")

	var invalid_time := [{"time": -1.0, "text": "गलत समय"}]
	assert(not bool(TimelineValidator.validate_event_order(invalid_time).ok), "Negative time must be rejected.")
	assert(not bool(TimelineValidator.validate_event_order([]).ok), "Empty lessons must be rejected.")

	print("PASS: authored lesson timeline order validation.")
	quit(0)
