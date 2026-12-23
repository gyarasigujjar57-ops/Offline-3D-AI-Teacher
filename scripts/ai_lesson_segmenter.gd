extends RefCounted
class_name AILessonSegmenter

# Converts a generated lesson into short speech/board segments.
# It preserves the authored order and never invents or rewrites lesson facts.

static func split_into_segments(source_text: String, max_chars: int = 220) -> PackedStringArray:
	var result := PackedStringArray()
	if max_chars < 40:
		return result

	var current := ""
	var normalized := source_text.replace("\r", "")
	for raw_line in normalized.split("\n", false):
		var line := raw_line.strip_edges()
		if line.is_empty():
			if not current.is_empty():
				result.append(current)
				current = ""
			continue

		line = line.replace("**", "").replace("__", "")
		while line.begins_with("#") or line.begins_with("- ") or line.begins_with("* "):
			if line.begins_with("#"):
				line = line.substr(1).strip_edges()
			else:
				line = line.substr(2).strip_edges()
		if line.is_empty():
			continue

		if line.length() > max_chars:
			for word in line.split(" ", false):
				if word.length() > max_chars:
					for character_index in range(word.length()):
						var character := word.substr(character_index, 1)
						if current.length() >= max_chars:
							result.append(current)
							current = ""
						current += character
				elif current.is_empty():
					current = word
				elif current.length() + word.length() + 1 <= max_chars:
					current += " " + word
				else:
					result.append(current)
					current = word
			continue

		if current.is_empty():
			current = line
		elif current.length() + line.length() + 1 <= max_chars:
			current += "\n" + line
		else:
			result.append(current)
			current = line

	if not current.is_empty():
		result.append(current)
	return result
