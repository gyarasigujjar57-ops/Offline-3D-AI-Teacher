extends SceneTree

const Prompt = preload("res://scripts/offline_teacher_prompt.gd")

func _initialize() -> void:
	var notes: Array[Dictionary] = [
		{"id": "offline-1", "title": "राजस्थान", "text": "राजस्थान की राजधानी जयपुर है।"},
		{"id": "offline-2", "title": "भारत", "text": "भारत की राजधानी नई दिल्ली है।"}
	]
	var built: Dictionary = Prompt.build("राजस्थान की राजधानी क्या है?", notes)
	assert(bool(built.ok), "Prompt should build from saved notes.")
	assert(str(built.prompt).contains("राजस्थान की राजधानी जयपुर है।"), "Prompt must include note text.")
	assert(str(built.prompt).contains("भारत की राजधानी नई दिल्ली है।"), "Prompt must include all active-profile notes.")
	assert(built.source_titles.size() == 2, "Prompt should preserve source titles.")
	assert(not bool(built.truncated), "Short notes should not be marked truncated.")

	var limited: Dictionary = Prompt.build("भारत की राजधानी?", notes, 25)
	assert(bool(limited.ok), "A small context limit should still produce a bounded prompt.")
	assert(bool(limited.truncated), "Truncation must be explicitly reported.")
	assert(str(limited.prompt).length() < 1000, "Prompt should not exceed a small context limit by a large amount.")

	var empty_question: Dictionary = Prompt.build("   ", notes)
	assert(not bool(empty_question.ok) and str(empty_question.error) == "empty_question", "Empty questions must be rejected.")
	var empty_notes: Array[Dictionary] = []
	var missing: Dictionary = Prompt.build("समझाओ", empty_notes)
	assert(not bool(missing.ok) and str(missing.error) == "no_saved_notes", "Missing notes must be reported.")
	print("Offline teacher prompt tests passed.")
	quit(0)
