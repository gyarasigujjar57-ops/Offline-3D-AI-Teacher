extends RefCounted
class_name LessonTimelineValidator

static func validate_event_order(events: Array) -> Dictionary:
	if events.is_empty():
		return {"ok": false, "error": "Lesson mein kam se kam ek event hona chahiye."}
	var previous_time := -1.0
	for index in range(events.size()):
		var event = events[index]
		if typeof(event) != TYPE_DICTIONARY or not event.has("time"):
			return {"ok": false, "error": "Event %d mein time missing hai." % (index + 1)}
		var value = event.time
		if (typeof(value) != TYPE_INT and typeof(value) != TYPE_FLOAT) or not is_finite(float(value)) or float(value) < 0.0:
			return {"ok": false, "error": "Event %d ka time valid non-negative number hona chahiye." % (index + 1)}
		if index > 0 and float(value) < previous_time:
			return {"ok": false, "error": "Event %d ka time pichhle event se pehle hai. Script ka order sahi karo." % (index + 1)}
		previous_time = float(value)
	return {"ok": true, "error": ""}
