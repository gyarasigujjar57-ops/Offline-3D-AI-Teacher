extends SceneTree

const FaceController = preload("res://scripts/teacher_face_controller.gd")
const MODEL_PATH := "res://assets/characters/teacher.glb"

func _initialize() -> void:
	call_deferred("_run_test")

func _run_test() -> void:
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		_fail("Teacher GLB must load")
		return
	var model := packed.instantiate() as Node3D
	root.add_child(model)

	var controller := FaceController.new()
	root.add_child(controller)
	if not controller.setup(model):
		_fail("Face controller must find the verified blink morphs")
		return
	if not controller.set_expression("friendly"):
		_fail("Friendly expression must be supported")
		return
	if controller.set_expression("not-a-real-expression"):
		_fail("Unknown expression must be rejected")
		return

	var smile_mesh: MeshInstance3D
	var smile_index := -1
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		for index in range(mesh_node.mesh.get_blend_shape_count()):
			if str(mesh_node.mesh.get_blend_shape_name(index)) == "mouthSmile":
				smile_mesh = mesh_node
				smile_index = index
				break
		if smile_index >= 0:
			break
	if smile_index < 0:
		_fail("Verified mouthSmile morph must exist")
		return

	controller._process(0.2)
	if smile_mesh.get_blend_shape_value(smile_index) <= 0.0:
		_fail("Friendly expression must animate the mouthSmile morph")
		return

	controller.set_expression("neutral")
	controller._process(0.2)
	if smile_mesh.get_blend_shape_value(smile_index) > 0.001:
		_fail("Neutral expression must return mouthSmile to zero")
		return

	print("PASS: facial expression presets, interpolation and unknown-expression guard.")
	quit(0)

func _fail(message: String) -> void:
	push_error("FACE_CONTROLLER_TEST_FAILED: " + message)
	quit(1)
