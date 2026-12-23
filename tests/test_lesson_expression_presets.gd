extends SceneTree

func _initialize() -> void:
	var expected := [
		"neutral", "friendly", "happy", "curious", "thinking", "serious",
		"sad", "surprised", "focused", "encouraging", "confused",
		"disappointed", "excited", "laughing", "gentle"
	]
	for expression in expected:
		assert(TeacherFaceController.EXPRESSION_PRESETS.has(expression), "Missing expression preset: " + expression)
	assert(not TeacherFaceController.EXPRESSION_PRESETS.has("invented_expression"), "Unknown expression must not be accepted")
	print("PASS: authored lesson emotion/expression preset registry.")
	quit(0)
