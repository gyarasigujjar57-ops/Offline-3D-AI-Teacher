extends SceneTree

func _initialize() -> void:
	var expected := ["camera", "board", "left", "right", "up", "down"]
	for direction in expected:
		assert(TeacherActions.GAZE_DIRECTIONS.has(direction), "Missing teacher gaze direction: " + direction)
	assert(not TeacherActions.GAZE_DIRECTIONS.has("behind"), "Unknown gaze direction must not be accepted")
	assert(TeacherRigController.HEAD_DIRECTIONS.has("camera"), "Rig must define camera direction")
	assert(TeacherRigController.HEAD_DIRECTIONS.has("board"), "Rig must define board direction")
	print("PASS: scripted teacher head gaze direction registry.")
	quit(0)
