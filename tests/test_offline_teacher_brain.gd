extends SceneTree

const Brain = preload("res://scripts/offline_teacher_brain.gd")

func _initialize() -> void:
	var brain = Brain.new()
	var count: int = brain.load_text("भारत की राजधानी नई दिल्ली है।\nराजस्थान की राजधानी जयपुर है।")
	if count != 2:
		push_error("BRAIN_LOAD_COUNT_FAILED")
		quit(1)
		return
	var result: Dictionary = brain.answer("राजस्थान की राजधानी क्या है?")
	if not bool(result.get("found", false)):
		push_error("BRAIN_RETRIEVAL_FAILED")
		quit(1)
		return
	if str(result.get("answer", "")).find("जयपुर") < 0:
		push_error("BRAIN_WRONG_RESULT")
		quit(1)
		return
	var missing: Dictionary = brain.answer("समुद्र में कौन सा ग्रह रहता है?")
	if bool(missing.get("found", false)):
		push_error("BRAIN_HALLUCINATION_GUARD_FAILED")
		quit(1)
		return
	print("OFFLINE_TEACHER_BRAIN_TEST_SUCCESS")
	quit(0)
