extends Node
class_name TeacherActions

# Authored clips from the imported teacher GLB take priority. Procedural
# fallback remains available for actions that the asset does not contain.
var teacher_root: Node3D
var head: Node3D
var right_arm: Node3D
var left_arm: Node3D
var animation_player: AnimationPlayer
var rig_controller: TeacherRigController
var face_controller: TeacherFaceController
var _active_tween: Tween

const GAZE_DIRECTIONS := ["camera", "board", "left", "right", "up", "down"]

const CLIP_ALIASES := {
	"idle": ["idle"],
	"talk": ["talk", "talk with gestures"],
	"wave": ["wave"],
	"walk": ["walk"],
	"write": ["write on the board"],
	"think": ["think"],
	"confident": ["talk with gestures"],
	"point": ["point at the board"]
}

func setup(root: Node3D) -> void:
	teacher_root = root
	head = root.find_child("Head", true, false) as Node3D
	right_arm = root.find_child("RightArm", true, false) as Node3D
	left_arm = root.find_child("LeftArm", true, false) as Node3D

	var players := root.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		animation_player = players[0] as AnimationPlayer

	rig_controller = TeacherRigController.new()
	rig_controller.name = "TeacherRigController"
	add_child(rig_controller)
	if not rig_controller.setup(root):
		rig_controller.queue_free()
		rig_controller = null

	face_controller = TeacherFaceController.new()
	face_controller.name = "TeacherFaceController"
	add_child(face_controller)
	if not face_controller.setup(root):
		face_controller.queue_free()
		face_controller = null

	play_idle()

func set_gaze(direction_name: String) -> bool:
	var direction := direction_name.to_lower()
	if not GAZE_DIRECTIONS.has(direction):
		return false
	if rig_controller:
		return rig_controller.set_head_direction(direction)
	if head:
		_stop_tween()
		var rotations := {
			"camera": Vector3.ZERO,
			"board": Vector3(-5.0, -22.0, 0.0),
			"left": Vector3(0.0, 18.0, 0.0),
			"right": Vector3(0.0, -18.0, 0.0),
			"up": Vector3(-12.0, 0.0, 0.0),
			"down": Vector3(12.0, 0.0, 0.0)
		}
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", rotations[direction], 0.28)
		return true
	return false

func set_expression(expression_name: String) -> bool:
	if face_controller == null:
		return false
	return face_controller.set_expression(expression_name)

func play_gesture(gesture_name: String) -> bool:
	var gesture := gesture_name.to_lower()
	match gesture:
		"none", "idle":
			play_idle()
			return true
		"open_palm", "emphasis":
			if _play_clip("confident"):
				return true
			_set_rig_action("talk")
			return rig_controller != null
		"point_board":
			point_to_board()
			return true
		"wave":
			play_wave()
			return true
		"write":
			play_write()
			return true
		"think":
			play_think()
			return true
		"talk":
			play_talk()
			return true
	return false

func play_idle() -> void:
	_set_expression("neutral")
	if _play_clip("idle"):
		return
	_set_rig_action("idle")
	return_to_neutral_if_no_rig()

func play_talk() -> void:
	_set_expression("friendly")
	if _play_clip("talk"):
		return
	_set_rig_action("talk")
	if rig_controller == null:
		face_camera()

func play_wave() -> void:
	_set_expression("happy")
	if _play_clip("wave"):
		return
	_set_rig_action("wave")
	if rig_controller == null:
		point_to_board()

func play_walk() -> void:
	_set_expression("neutral")
	if not _play_clip("walk"):
		_set_rig_action("walk")

func play_write() -> void:
	_set_expression("serious")
	if not _play_clip("write"):
		_set_rig_action("write")

func play_think() -> void:
	_set_expression("thinking")
	if not _play_clip("think"):
		_set_rig_action("think")

func face_camera() -> void:
	set_gaze("camera")
	if _play_clip("confident"):
		return
	if rig_controller:
		rig_controller.set_action("idle")
		return
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.35)

func look_at_board() -> void:
	set_gaze("board")
	_set_expression("curious")
	if _play_clip("think"):
		return
	if rig_controller:
		rig_controller.set_action("think")
		return
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3(0, -24, 0), 0.35)

func point_to_board() -> void:
	_set_expression("curious")
	if _play_clip("point"):
		return
	if rig_controller:
		rig_controller.set_action("point")
		return
	_stop_tween()
	if right_arm:
		_active_tween = create_tween()
		_active_tween.tween_property(right_arm, "rotation_degrees", Vector3(0, 0, -48), 0.35)

func return_to_neutral() -> void:
	_set_expression("neutral")
	if _play_clip("idle"):
		return
	if rig_controller:
		rig_controller.set_action("neutral")
		rig_controller.reset_pose()
		return
	return_to_neutral_if_no_rig()

func return_to_neutral_if_no_rig() -> void:
	if rig_controller:
		rig_controller.set_action("idle")
		return
	_stop_tween()
	_active_tween = create_tween()
	if head:
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.3)
	if right_arm:
		_active_tween.parallel().tween_property(right_arm, "rotation_degrees", Vector3.ZERO, 0.3)
	if left_arm:
		_active_tween.parallel().tween_property(left_arm, "rotation_degrees", Vector3.ZERO, 0.3)

func _set_expression(expression_name: String) -> void:
	if face_controller:
		face_controller.set_expression(expression_name)

func _set_rig_action(action_name: String) -> void:
	if rig_controller:
		rig_controller.set_action(action_name)

func _normalize_clip_name(value: String) -> String:
	return value.to_lower().replace(" ", "").replace("_", "").replace("-", "")

func _play_clip(requested_name: String) -> bool:
	if animation_player == null:
		return false

	var candidates: Array = CLIP_ALIASES.get(requested_name.to_lower(), [requested_name])
	var available := animation_player.get_animation_list()
	for candidate in candidates:
		var wanted := _normalize_clip_name(str(candidate))
		for actual in available:
			if _normalize_clip_name(str(actual)) == wanted:
				_stop_tween()
				animation_player.play(str(actual), 0.18)
				return true
	return false

func _stop_tween() -> void:
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
