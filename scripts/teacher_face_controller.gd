extends Node
class_name TeacherFaceController

# Drives verified morph targets from The Gentleman GLB.
# Facial expression weights blend smoothly; eye blinks remain independently animated.

const EXPRESSION_PRESETS := {
	"neutral": {},
	"friendly": {"mouthSmile": 0.38, "browInnerUp": 0.08},
	"happy": {"mouthSmile": 0.68, "eyeSquintLeft": 0.12, "eyeSquintRight": 0.12, "browOuterUpLeft": 0.12, "browOuterUpRight": 0.12},
	"curious": {"browInnerUp": 0.28, "eyeWideLeft": 0.12, "eyeWideRight": 0.12},
	"thinking": {"browInnerUp": 0.16, "mouthPucker": 0.08},
	"serious": {"browDownLeft": 0.22, "browDownRight": 0.22, "mouthPress": 0.12},
	"sad": {"mouthFrown": 0.34, "browInnerUp": 0.20},
	"surprised": {"eyeWideLeft": 0.48, "eyeWideRight": 0.48, "browOuterUpLeft": 0.38, "browOuterUpRight": 0.38},
	"focused": {"browDownLeft": 0.12, "browDownRight": 0.12, "eyeWideLeft": 0.10, "eyeWideRight": 0.10},
	"encouraging": {"mouthSmile": 0.48, "browInnerUp": 0.12},
	"confused": {"browInnerUp": 0.24, "eyeWideLeft": 0.08, "eyeWideRight": 0.08, "mouthPucker": 0.06},
	"disappointed": {"mouthFrown": 0.24, "browInnerUp": 0.12},
	"excited": {"mouthSmile": 0.72, "eyeWideLeft": 0.18, "eyeWideRight": 0.18, "browOuterUpLeft": 0.20, "browOuterUpRight": 0.20},
	"laughing": {"mouthSmile": 0.82, "eyeSquintLeft": 0.24, "eyeSquintRight": 0.24},
	"gentle": {"mouthSmile": 0.20, "browInnerUp": 0.06}
}

var _blink_targets: Array[Dictionary] = []
var _expression_targets: Array[Dictionary] = []
var _next_blink := 2.0
var _phase := 0.0
var _blink_value := 0.0
var _blink_duration := 0.14
var _expression_speed := 4.5
var _rng := RandomNumberGenerator.new()

func setup(model_root: Node3D) -> bool:
	_blink_targets.clear()
	_expression_targets.clear()
	if model_root == null:
		return false

	for node in model_root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		for shape_index in range(mesh_node.mesh.get_blend_shape_count()):
			var shape_name := str(mesh_node.mesh.get_blend_shape_name(shape_index))
			if shape_name == "eyeBlinkLeft" or shape_name == "eyeBlinkRight":
				_blink_targets.append({"mesh": mesh_node, "index": shape_index})
			elif _is_expression_shape(shape_name):
				_expression_targets.append({
					"mesh": mesh_node,
					"index": shape_index,
					"name": shape_name,
					"current": 0.0,
					"target": 0.0
				})

	_rng.randomize()
	_next_blink = _rng.randf_range(1.8, 4.5)
	return not _blink_targets.is_empty()

func _is_expression_shape(shape_name: String) -> bool:
	for preset in EXPRESSION_PRESETS.values():
		if preset.has(shape_name):
			return true
	return false

func set_expression(expression_name: String) -> bool:
	var key := expression_name.to_lower()
	if not EXPRESSION_PRESETS.has(key):
		return false
	var weights: Dictionary = EXPRESSION_PRESETS[key]
	for target in _expression_targets:
		target["target"] = clampf(float(weights.get(str(target["name"]), 0.0)), 0.0, 1.0)
	return true

func get_supported_expressions() -> PackedStringArray:
	var result := PackedStringArray()
	for key in EXPRESSION_PRESETS.keys():
		result.append(str(key))
	return result

func _process(delta: float) -> void:
	_update_blink(delta)
	_update_expression(delta)

func _update_blink(delta: float) -> void:
	if _blink_targets.is_empty():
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

func _update_expression(delta: float) -> void:
	for target in _expression_targets:
		var current := float(target["current"])
		var wanted := float(target["target"])
		current = move_toward(current, wanted, _expression_speed * delta)
		target["current"] = current
		var mesh_node := target["mesh"] as MeshInstance3D
		if is_instance_valid(mesh_node):
			mesh_node.set_blend_shape_value(int(target["index"]), current)

func _apply_blink(value: float) -> void:
	for target in _blink_targets:
		var mesh_node := target["mesh"] as MeshInstance3D
		if is_instance_valid(mesh_node):
			mesh_node.set_blend_shape_value(int(target["index"]), value)

func reset_expression() -> void:
	set_expression("neutral")
