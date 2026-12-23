extends RefCounted
class_name LessonMediaValidator

static func validate_event(event: Dictionary) -> Dictionary:
	if not event.has("media_type"):
		if event.has("media_path"):
			return {"ok": false, "error": "media_path ke saath media_type bhi dena zaroori hai."}
		return {"ok": true, "error": ""}
	var media_type := str(event.get("media_type", "")).to_lower()
	if not ["image", "video", "hide"].has(media_type):
		return {"ok": false, "error": "media_type sirf image, video ya hide ho sakta hai."}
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
	if event.has("media_caption") and typeof(event.media_caption) != TYPE_STRING:
		return {"ok": false, "error": "media_caption string hona chahiye."}
	return {"ok": true, "error": ""}
