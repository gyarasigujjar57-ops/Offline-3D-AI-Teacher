extends RefCounted
class_name TeacherTestSession

# The session has no fixed question-count ceiling. The caller supplies the
# generated/selected question set; device memory and available content remain
# the practical limits.

var requested_count: int = 15
var questions: Array[Dictionary] = []
var answers: Dictionary = {}
var active: bool = false

func set_question_count(count: int) -> bool:
	if count < 1:
		return false
	requested_count = count
	return true

func start(question_bank: Array[Dictionary]) -> Dictionary:
	if question_bank.is_empty():
		return {"ok": false, "error": "question_bank_empty"}
	if question_bank.size() < requested_count:
		return {
			"ok": false,
			"error": "not_enough_questions",
			"requested": requested_count,
			"available": question_bank.size()
		}
	questions.clear()
	answers.clear()
	for index in range(requested_count):
		var question: Dictionary = question_bank[index].duplicate(true)
		if str(question.get("id", "")).is_empty() or str(question.get("question", "")).strip_edges().is_empty():
			questions.clear()
			return {"ok": false, "error": "invalid_question", "index": index}
		questions.append(question)
	active = true
	return {"ok": true, "question_count": questions.size()}

func submit_answer(question_id: String, answer: Variant) -> bool:
	if not active or question_id.is_empty():
		return false
	for question in questions:
		if str(question.get("id", "")) == question_id:
			answers[question_id] = answer
			return true
	return false

func finish() -> Dictionary:
	if not active:
		return {"ok": false, "error": "no_active_test"}
	var correct := 0
	var evaluated := 0
	for question in questions:
		if not question.has("correct_answer"):
			continue
		evaluated += 1
		var question_id := str(question.get("id", ""))
		if answers.has(question_id) and answers[question_id] == question.correct_answer:
			correct += 1
	var result := {
		"ok": true,
		"total": questions.size(),
		"answered": answers.size(),
		"evaluated": evaluated,
		"correct": correct,
		"score_percent": (float(correct) / float(evaluated) * 100.0) if evaluated > 0 else 0.0
	}
	active = false
	return result

func reset() -> void:
	questions.clear()
	answers.clear()
	active = false
