extends RefCounted
class_name OfflineTeacherPrompt

# Builds a grounded prompt from only the active Offline Teacher's saved notes.
# This prepares context for the local LLM; it does not perform inference.

const DEFAULT_MAX_CONTEXT_CHARS := 12000

static func build(question: String, notes: Array[Dictionary], max_context_chars: int = DEFAULT_MAX_CONTEXT_CHARS) -> Dictionary:
	var clean_question := question.strip_edges()
	if clean_question.is_empty():
		return {"ok": false, "error": "empty_question", "prompt": "", "source_titles": [], "truncated": false}
	if max_context_chars <= 0:
		return {"ok": false, "error": "invalid_context_limit", "prompt": "", "source_titles": [], "truncated": false}

	var context := ""
	var source_titles: Array[String] = []
	var truncated := false
	for note in notes:
		var title := str(note.get("title", "बिना शीर्षक")).strip_edges()
		var body := str(note.get("text", "")).strip_edges()
		if body.is_empty():
			continue
		var section := "\n\n### " + (title if not title.is_empty() else "बिना शीर्षक") + "\n" + body
		var remaining := max_context_chars - context.length()
		if remaining <= 0:
			truncated = true
			break
		if section.length() > remaining:
			context += section.substr(0, remaining)
			source_titles.append(title)
			truncated = true
			break
		context += section
		source_titles.append(title)

	if context.is_empty():
		return {"ok": false, "error": "no_saved_notes", "prompt": "", "source_titles": [], "truncated": false}

	var prompt := "नीचे दिए गए विद्यार्थी के सेव किए हुए Notes ही इस प्रश्न का मुख्य स्रोत हैं।\n"
	prompt += "Notes के बाहर की जानकारी तभी जोड़ो जब वह सामान्य व्याख्या के लिए आवश्यक हो; उसे Notes से अलग बताओ।\n"
	prompt += "Notes में उत्तर न मिले तो साफ कहो कि उपलब्ध Notes में यह जानकारी नहीं है। कोई तथ्य, तारीख या परिभाषा मत गढ़ो।\n"
	prompt += "पहले सरल देवनागरी हिंदी में समझाओ, फिर उदाहरण दो, फिर 2-3 मुख्य बिंदुओं का सार दो।\n"
	prompt += "अगर विद्यार्थी ने पढ़ाने को कहा है तो छोटे क्रमबद्ध हिस्सों में पढ़ाओ; एक ही जवाब में बहुत लंबा पाठ मत ठूँसो।\n"
	prompt += "\n--- विद्यार्थी के Notes ---" + context
	prompt += "\n\n--- विद्यार्थी का प्रश्न ---\n" + clean_question
	return {"ok": true, "error": "", "prompt": prompt, "source_titles": source_titles, "truncated": truncated}
