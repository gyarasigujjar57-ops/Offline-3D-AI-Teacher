extends SceneTree

const LipSync = preload("res://scripts/teacher_lip_sync.gd")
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
	var controller := LipSync.new()
	root.add_child(controller)
	if not controller.setup(model):
		_fail("Controller must find viseme morph targets")
		return
	if not controller.set_viseme("PP"):
		_fail("PP viseme must be supported")
		return
	var pp := _find_morph(model, "viseme_PP")
	var aa := _find_morph(model, "viseme_aa")
	if pp.is_empty() or aa.is_empty():
		_fail("Expected PP and aa morphs must exist in teacher asset")
		return
	controller._process(0.05)
	if float(pp.mesh.get_blend_shape_value(pp.index)) <= 0.0:
		_fail("PP viseme must animate its morph target")
		return
	if controller.set_viseme("not-a-viseme"):
		_fail("Unknown viseme must be rejected")
		return
	if not controller.start_viseme_timeline([
		{"at": 0.0, "duration": 0.2, "viseme": "PP"},
		{"at": 0.2, "duration": 0.2, "viseme": "aa"}
	]):
		_fail("Valid timestamped viseme timeline must start")
		return
	controller._process(0.05)
	controller._process(0.2)
	if float(aa.mesh.get_blend_shape_value(aa.index)) <= 0.0:
		_fail("Timeline must advance from PP to aa")
		return
	controller._process(0.2)
	if float(aa.mesh.get_blend_shape_value(aa.index)) > 0.001:
		_fail("Timeline must return to silence after its final event")
		return
	if not controller.start_viseme_timeline([
		{"at": 0.0, "duration": 0.1, "viseme": "PP"},
		{"at": 0.1, "duration": 0.2, "viseme": "aa"}
	], true):
		_fail("Audio-clock viseme timeline must start")
		return
	controller._process(0.05)
	if float(pp.mesh.get_blend_shape_value(pp.index)) <= 0.0:
		_fail("External clock timeline should begin at time zero")
		return
	controller.set_timeline_time(0.15)
	controller._process(0.05)
	if float(aa.mesh.get_blend_shape_value(aa.index)) <= 0.0:
		_fail("External audio clock must select the matching viseme")
		return
	print("PASS: viseme detection, manual morph control, timeline sequencing, audio-clock sync and silence reset.")
	quit(0)

func _find_morph(model: Node3D, wanted: String) -> Dictionary:
	for node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		for index in range(mesh_node.mesh.get_blend_shape_count()):
			if str(mesh_node.mesh.get_blend_shape_name(index)) == wanted:
				return {"mesh": mesh_node, "index": index}
	return {}

func _fail(message: String) -> void:
	push_error("LIP_SYNC_TEST_FAILED: " + message)
	quit(1)
