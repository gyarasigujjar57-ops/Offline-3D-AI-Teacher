extends Control
class_name LessonAnnotationOverlay

var annotations: Array = []

func set_annotations(value: Array) -> void:
	annotations = value.duplicate(true)
	queue_redraw()

func clear_annotations() -> void:
	annotations.clear()
	queue_redraw()

func _draw() -> void:
	var bounds := size
	if bounds.x <= 0.0 or bounds.y <= 0.0:
		return
	for item in annotations:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var kind := str(item.get("type", ""))
		var x := float(item.get("x", 0.0)) * bounds.x
		var y := float(item.get("y", 0.0)) * bounds.y
		var w := float(item.get("width", 0.0)) * bounds.x
		var h := float(item.get("height", 0.0)) * bounds.y
		var color := Color.from_string(str(item.get("color", "#ff3030")), Color.RED)
		var thickness := float(item.get("thickness", 4.0))
		match kind:
			"circle":
				var center := Vector2(x + w * 0.5, y + h * 0.5)
				var radius := maxf(minf(absf(w), absf(h)) * 0.5, 1.0)
				draw_arc(center, radius, 0.0, TAU, 64, color, thickness, true)
			"highlight":
				var fill := color
				fill.a = float(item.get("opacity", 0.28))
				draw_rect(Rect2(Vector2(x, y), Vector2(w, h)), fill, true)
				draw_rect(Rect2(Vector2(x, y), Vector2(w, h)), color, false, thickness)
			"underline":
				draw_line(Vector2(x, y + h), Vector2(x + w, y + h), color, thickness, true)
			"arrow":
				var start := Vector2(x, y)
				var finish := Vector2(x + w, y + h)
				draw_line(start, finish, color, thickness, true)
				var direction := (finish - start).normalized()
				var side := Vector2(-direction.y, direction.x)
				var head := maxf(12.0, thickness * 3.5)
				draw_line(finish, finish - direction * head + side * head * 0.55, color, thickness, true)
				draw_line(finish, finish - direction * head - side * head * 0.55, color, thickness, true)
