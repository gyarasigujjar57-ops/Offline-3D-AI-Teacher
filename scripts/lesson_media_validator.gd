extends RefCounted
class_name LessonMediaValidator

static func validate_event(event: Dictionary) -> Dictionary:
	if event.has("media_caption") and typeof(event.media_caption) != TYPE_STRING:
		return {"ok": false, "error": "media_caption string hona chahiye."}
	if event.has("board_text") and typeof(event.board_text) != TYPE_STRING:
		return {"ok": false, "error": "board_text string hona chahiye."}
	if event.has("page_number"):
		if typeof(event.page_number) != TYPE_INT or int(event.page_number) < 1:
			return {"ok": false, "error": "page_number positive integer hona chahiye."}
	if event.has("board_media"):
		var board_check := validate_board_media(event.board_media)
		if not bool(board_check.get("ok", false)):
			return board_check
	if not event.has("media_type"):
		if event.has("media_path"):
			return {"ok": false, "error": "media_path ke saath media_type bhi dena zaroori hai."}
		return {"ok": true, "error": ""}
	var media_type := str(event.get("media_type", "")).to_lower()
	if not ["image", "video", "hide"].has(media_type):
		return {"ok": false, "error": "media_type sirf image, video ya hide ho sakta hai."}
	if media_type in ["image", "video"] and not event.has("page_number"):
		return {"ok": false, "error": "Har image/video event mein page_number dena zaroori hai."}
	if media_type == "hide":
		if event.has("media_path") and not str(event.media_path).is_empty():
			return {"ok": false, "error": "hide media event mein media_path nahi dena hai."}
		return {"ok": true, "error": ""}
	if not event.has("media_path") or typeof(event.media_path) != TYPE_STRING:
		return {"ok": false, "error": "image/video event mein media_path string zaroori hai."}
	var path := str(event.media_path).strip_edges()
	if path.is_empty() or not (path.begins_with("res://") or path.begins_with("user://")):
		return {"ok": false, "error": "media_path local res:// ya user:// path hona chahiye."}
	if not ResourceLoader.exists(path):
		return {"ok": false, "error": "Media file nahi mili: " + path}
	var resource = load(path)
	if media_type == "image" and not (resource is Texture2D):
		return {"ok": false, "error": "image media_path ko Texture2D hona chahiye."}
	if media_type == "video" and not (resource is VideoStream):
		return {"ok": false, "error": "video media_path ko VideoStream hona chahiye. Godot-compatible video resource use karo."}
	if event.has("annotations"):
		var annotation_check := validate_annotations(event.annotations)
		if not bool(annotation_check.get("ok", false)):
			return annotation_check
	return {"ok": true, "error": ""}

static func validate_annotations(value) -> Dictionary:
	if typeof(value) != TYPE_ARRAY:
		return {"ok": false, "error": "annotations array hona chahiye."}
	var allowed_types := ["circle", "arrow", "underline", "highlight"]
	for index in range(value.size()):
		var item = value[index]
		if typeof(item) != TYPE_DICTIONARY:
			return {"ok": false, "error": "Annotation %d object hona chahiye." % (index + 1)}
		var kind := str(item.get("type", "")).to_lower()
		if not allowed_types.has(kind):
			return {"ok": false, "error": "Annotation %d ka type supported nahi hai." % (index + 1)}
		for field in ["x", "y", "width", "height"]:
			if not item.has(field) or (typeof(item[field]) != TYPE_INT and typeof(item[field]) != TYPE_FLOAT):
				return {"ok": false, "error": "Annotation %d mein %s number zaroori hai." % [index + 1, field]}
			var number := float(item[field])
			if not is_finite(number) or number < 0.0 or number > 1.0:
				return {"ok": false, "error": "Annotation %d ke coordinates 0 se 1 ke beech hone chahiye." % (index + 1)}
		if float(item.width) <= 0.0 or float(item.height) <= 0.0:
			return {"ok": false, "error": "Annotation %d ki width/height zero se zyada honi chahiye." % (index + 1)}
		if float(item.x) + float(item.width) > 1.0 or float(item.y) + float(item.height) > 1.0:
			return {"ok": false, "error": "Annotation %d image boundary ke bahar ja raha hai." % (index + 1)}
		if item.has("color"):
			if typeof(item.color) != TYPE_STRING or not (str(item.color).length() == 7 or str(item.color).length() == 9) or not str(item.color).begins_with("#"):
				return {"ok": false, "error": "Annotation %d ka color #RRGGBB ya #RRGGBBAA format mein hona chahiye." % (index + 1)}
		if item.has("thickness"):
			if (typeof(item.thickness) != TYPE_INT and typeof(item.thickness) != TYPE_FLOAT) or not is_finite(float(item.thickness)) or float(item.thickness) <= 0.0 or float(item.thickness) > 24.0:
				return {"ok": false, "error": "Annotation %d ka thickness 0 se 24 ke beech hona chahiye." % (index + 1)}
		if item.has("opacity"):
			if (typeof(item.opacity) != TYPE_INT and typeof(item.opacity) != TYPE_FLOAT) or not is_finite(float(item.opacity)) or float(item.opacity) < 0.0 or float(item.opacity) > 1.0:
				return {"ok": false, "error": "Annotation %d ki opacity 0 se 1 ke beech honi chahiye." % (index + 1)}
	return {"ok": true, "error": ""}

static func validate_board_media(value) -> Dictionary:
	if typeof(value) != TYPE_ARRAY:
		return {"ok": false, "error": "board_media array hona chahiye."}
	for index in range(value.size()):
		var item = value[index]
		if typeof(item) != TYPE_DICTIONARY:
			return {"ok": false, "error": "Board photo %d object hona chahiye." % (index + 1)}

		# Validate authored metadata before touching the file system so the user
		# receives the most useful error even when multiple fields are invalid.
		if not item.has("page_number") or typeof(item.page_number) != TYPE_INT or int(item.page_number) < 1:
			return {"ok": false, "error": "Board photo %d ka positive page_number zaroori hai." % (index + 1)}
		for field in ["x", "y", "width", "height"]:
			if not item.has(field) or (typeof(item[field]) != TYPE_INT and typeof(item[field]) != TYPE_FLOAT):
				return {"ok": false, "error": "Board photo %d mein %s number zaroori hai." % [index + 1, field]}
			var number := float(item[field])
			if not is_finite(number) or number < 0.0 or number > 1.0:
				return {"ok": false, "error": "Board photo %d ke coordinates 0 se 1 ke beech hone chahiye." % (index + 1)}
		if float(item.width) <= 0.0 or float(item.height) <= 0.0 or float(item.x) + float(item.width) > 1.0 or float(item.y) + float(item.height) > 1.0:
			return {"ok": false, "error": "Board photo %d board boundary ke andar honi chahiye." % (index + 1)}
		if item.has("rotation") and ((typeof(item.rotation) != TYPE_INT and typeof(item.rotation) != TYPE_FLOAT) or not is_finite(float(item.rotation))):
			return {"ok": false, "error": "Board photo %d rotation number hona chahiye." % (index + 1)}

		if not item.has("path") or typeof(item.path) != TYPE_STRING:
			return {"ok": false, "error": "Board photo %d ka path string zaroori hai." % (index + 1)}
		var path := str(item.path).strip_edges()
		if path.is_empty() or not (path.begins_with("res://") or path.begins_with("user://")):
			return {"ok": false, "error": "Board photo %d ka local file path nahi mila." % (index + 1)}
		if path.begins_with("res://"):
			if not ResourceLoader.exists(path) or not (load(path) is Texture2D):
				return {"ok": false, "error": "Board photo %d Texture2D image honi chahiye." % (index + 1)}
		else:
			if not FileAccess.file_exists(path):
				return {"ok": false, "error": "Board photo %d ki user image file nahi mili." % (index + 1)}
			var image := Image.new()
			if image.load(path) != OK:
				return {"ok": false, "error": "Board photo %d ki image file read nahi hui." % (index + 1)}
	return {"ok": true, "error": ""}
