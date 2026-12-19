extends Node
class_name TeacherActions

# Uses authored clips from the imported GLB when available.
# Keeps procedural placeholder actions as a fallback.
var teacher_root: Node3D
var head: Node3D
var right_arm: Node3D
var left_arm: Node3D
var animation_player: AnimationPlayer
var _active_tween: Tween

func setup(root: Node3D) -> void:
	teacher_root = root
	head = root.find_child("Head", true, false) as Node3D
	right_arm = root.find_child("RightArm", true, false) as Node3D
	left_arm = root.find_child("LeftArm", true, false) as Node3D
	var players := root.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		animation_player = players[0] as AnimationPlayer
		_play_clip("Idle")

func play_idle() -> void:
	if not _play_clip("Idle"):
		return_to_neutral()

func play_talk() -> void:
	if not _play_clip("Talk"):
		face_camera()

func play_wave() -> void:
	if not _play_clip("Wave"):
		point_to_board()

func face_camera() -> void:
	if _play_clip("Confident"):
		return
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.35)

func look_at_board() -> void:
	if _play_clip("Think"):
		return
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3(0, -24, 0), 0.35)

func point_to_board() -> void:
	if _play_clip("Confident"):
		return
	_stop_tween()
	if right_arm:
		_active_tween = create_tween()
		_active_tween.tween_property(right_arm, "rotation_degrees", Vector3(0, 0, -48), 0.35)

func return_to_neutral() -> void:
	if _play_clip("Idle"):
		return
	_stop_tween()
	_active_tween = create_tween()
	if head:
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.3)
	if right_arm:
		_active_tween.parallel().tween_property(right_arm, "rotation_degrees", Vector3.ZERO, 0.3)
	if left_arm:
		_active_tween.parallel().tween_property(left_arm, "rotation_degrees", Vector3.ZERO, 0.3)

func _play_clip(clip_name: String) -> bool:
	if animation_player == null or not animation_player.has_animation(clip_name):
		return false
	_stop_tween()
	animation_player.play(clip_name)
	return true

func _stop_tween() -> void:
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
