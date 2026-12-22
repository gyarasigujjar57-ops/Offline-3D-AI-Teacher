extends Node
class_name TeacherFaceController

# Uses the verified eyeBlinkLeft / eyeBlinkRight morph targets.
# Expressions are intentionally not guessed: only confirmed blink targets are driven.

var _targets: Array[Dictionary] = []
var _next_blink := 2.0
var _phase := 0.0
var _blink_value := 0.0
var _blink_duration := 0.14
var _rng := RandomNumberGenerator.new()

func setup(model_root: Node3D) -> bool:
	_targets.clear()
	if model_root == null:
		return false
	for node in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var left_index := -1
		var right_index := -1
		for shape_index in range(mesh_node.mesh.get_blend_shape_count()):
			var shape_name := str(mesh_node.mesh.get_blend_shape_name(shape_index))
			if shape_name == "eyeBlinkLeft":
				left_index = shape_index
			elif shape_name == "eyeBlinkRight":
				right_index = shape_index
		if left_index >= 0:
			_targets.append({"mesh": mesh_node, "index": left_index})
		if right_index >= 0:
			_targets.append({"mesh": mesh_node, "index": right_index})
	_rng.randomize()
	_next_blink = _rng.randf_range(1.8, 4.5)
	return not _targets.is_empty()

func _process(delta: float) -> void:
	if _targets.is_empty():
		return
	_next_blink -= delta
	if _next_blink <= 0.0 and _phase == 0.0:
		_phase = 0.0001
		_blink_value = 0.0
	var closing_time := _blink_duration * 0.42
	var opening_time := _blink_duration * 0.58
	if _phase > 0.0:
		_phase += delta
		if _phase <= closing_time:
			_blink_value = clampf(_phase / closing_time, 0.0, 1.0)
		else:
			_blink_value = 1.0 - clampf((_phase - closing_time) / opening_time, 0.0, 1.0)
		_apply_blink(_blink_value)
		if _phase >= _blink_duration:
			_phase = 0.0
			_blink_value = 0.0
			_apply_blink(0.0)
			_next_blink = _rng.randf_range(2.0, 5.0)

func _apply_blink(value: float) -> void:
	for target in _targets:
		var mesh_node := target["mesh"] as MeshInstance3D
		mesh_node.set_blend_shape_value(int(target["index"]), value)
