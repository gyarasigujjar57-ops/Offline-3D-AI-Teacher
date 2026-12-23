extends SceneTree

const Store = preload("res://scripts/teacher_study_store.gd")
const Context = preload("res://scripts/offline_study_context.gd")

func _initialize() -> void:
	var store = Store.new(Store.OFFLINE)
	var note_id: String = store.add_note(
		"परीक्षण नोट",
		"राजस्थान की राजधानी जयपुर है। भारत की राजधानी नई दिल्ली है।",
		"text"
	)
	if note_id.is_empty():
		push_error("STUDY_CONTEXT_NOTE_CREATE_FAILED")
		quit(1)
		return
	var context = Context.new(store)
	var result: Dictionary = context.answer("राजस्थान की राजधानी क्या है?")
	if not bool(result.get("found", false)):
		push_error("STUDY_CONTEXT_ANSWER_NOT_FOUND")
		store.delete_note(note_id)
		quit(1)
		return
	if str(result.get("answer", "")).find("जयपुर") < 0:
		push_error("STUDY_CONTEXT_WRONG_ANSWER")
		store.delete_note(note_id)
		quit(1)
		return
	var sources: Array = result.get("sources", [])
	if sources.is_empty() or str(sources[0].get("title", "")) != "परीक्षण नोट":
		push_error("STUDY_CONTEXT_SOURCE_MISSING")
		store.delete_note(note_id)
		quit(1)
		return
	var missing: Dictionary = context.answer("अंतरिक्ष में कौन सा समुद्र बहता है?")
	if bool(missing.get("found", false)):
		push_error("STUDY_CONTEXT_HALLUCINATION_GUARD_FAILED")
		store.delete_note(note_id)
		quit(1)
		return
	store.delete_note(note_id)
	print("OFFLINE_STUDY_CONTEXT_TEST_SUCCESS")
	quit(0)
