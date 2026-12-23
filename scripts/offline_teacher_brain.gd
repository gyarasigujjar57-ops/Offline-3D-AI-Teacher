extends RefCounted
class_name OfflineTeacherBrain

# Lightweight offline retrieval over text explicitly supplied to this object.
# This is not a generative AI model and must not invent missing facts.

var _paragraphs: Array[String] = []

func load_text(source_text: String) -> int:
	_paragraphs.clear()
	var normalized := source_text.replace("\r", "\n")
	for raw in normalized.split("\n"):
		var paragraph := str(raw).strip_edges()
		if not paragraph.is_empty():
			_paragraphs.append(paragraph)
	return _paragraphs.size()

func clear() -> void:
	_paragraphs.clear()

func has_content() -> bool:
	return not _paragraphs.is_empty()

func answer(question: String, max_results: int = 3) -> Dictionary:
	var query_terms := _terms(question)
	if query_terms.is_empty():
		return {"found": false, "answer": "", "confidence": 0.0, "matches": []}
	var ranked: Array[Dictionary] = []
	for paragraph in _paragraphs:
		var terms := _terms(paragraph)
		var overlap := 0
		for term in query_terms:
			if terms.has(term):
				overlap += 1
		if overlap > 0:
			var score := float(overlap) / float(query_terms.size())
			ranked.append({"text": paragraph, "score": score})
	ranked.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a.score) > float(b.score)
	)
	var matches: Array[Dictionary] = []
	for index in range(mini(max_results, ranked.size())):
		matches.append(ranked[index])
	if matches.is_empty():
		return {"found": false, "answer": "", "confidence": 0.0, "matches": []}
	var best := float(matches[0].score)
	return {
		"found": best >= 0.25,
		"answer": str(matches[0].text) if best >= 0.25 else "",
		"confidence": best,
		"matches": matches
	}

func _terms(value: String) -> Array[String]:
	var cleaned := value.to_lower()
	for punctuation in [".", ",", "?", "!", ":", ";", "(", ")", "[", "]", "{", "}", "\"", "'", "।", "॥"]:
		cleaned = cleaned.replace(punctuation, " ")
	var output: Array[String] = []
	for raw_term in cleaned.split(" ", false):
		var term := str(raw_term).strip_edges()
		if term.length() >= 2 and not output.has(term):
			output.append(term)
	return output
