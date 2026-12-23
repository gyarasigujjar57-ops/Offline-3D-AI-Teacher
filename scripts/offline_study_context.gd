extends RefCounted
class_name OfflineStudyContext

# Searches only notes owned by the supplied teacher store.
# Every answer keeps its source note attached; this is retrieval, not generation.

const Brain = preload("res://scripts/offline_teacher_brain.gd")

var _store: TeacherStudyStore

func _init(store: TeacherStudyStore = null) -> void:
	_store = store

func set_store(store: TeacherStudyStore) -> void:
	_store = store

func answer(question: String, max_results: int = 3) -> Dictionary:
	if _store == null:
		return {"found": false, "answer": "", "confidence": 0.0, "sources": [], "error": "store_unavailable"}
	if question.strip_edges().is_empty():
		return {"found": false, "answer": "", "confidence": 0.0, "sources": [], "error": "empty_question"}
	var ranked: Array[Dictionary] = []
	for note in _store.get_notes():
		var brain = Brain.new()
		brain.load_text(str(note.get("text", "")))
		var result: Dictionary = brain.answer(question, 2)
		if bool(result.get("found", false)):
			ranked.append({
				"title": str(note.get("title", "बिना शीर्षक")),
				"note_id": str(note.get("id", "")),
				"source_type": str(note.get("source_type", "text")),
				"answer": str(result.get("answer", "")),
				"confidence": float(result.get("confidence", 0.0))
			})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.confidence) > float(b.confidence)
	)
	var sources: Array[Dictionary] = []
	for index in range(mini(max_results, ranked.size())):
		sources.append(ranked[index])
	if sources.is_empty():
		return {"found": false, "answer": "", "confidence": 0.0, "sources": []}
	return {
		"found": true,
		"answer": str(sources[0].answer),
		"confidence": float(sources[0].confidence),
		"sources": sources,
		"teacher_profile": _store.teacher_id
	}
