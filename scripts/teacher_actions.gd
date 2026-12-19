extends Node
class_name TeacherActions

# Procedural placeholder actions; final human animation needs a rigged model.
var teacher_root: Node3D
var head: Node3D
var right_arm: Node3D
var left_arm: Node3D
var _active_tween: Tween

func setup(root: Node3D) -> void:
	teacher_root = root
	head = root.get_node_or_null("Head")
	right_arm = root.get_node_or_null("RightArm")
	left_arm = root.get_node_or_null("LeftArm")

func face_camera() -> void:
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.35)

func look_at_board() -> void:
	_stop_tween()
	if head:
		_active_tween = create_tween()
		_active_tween.tween_property(head, "rotation_degrees", Vector3(0, -24, 0), 0.35)

func point_to_board() -> void:
	_stop_tween()
	if right_arm:
		_active_tween = create_tween()
		_active_tween.tween_property(right_arm, "rotation_degrees", Vector3(0, 0, -48), 0.35)

func return_to_neutral() -> void:
	_stop_tween()
	_active_tween = create_tween()
	if head:
		_active_tween.tween_property(head, "rotation_degrees", Vector3.ZERO, 0.3)
	if right_arm:
		_active_tween.parallel().tween_property(right_arm, "rotation_degrees", Vector3.ZERO, 0.3)
	if left_arm:
		_active_tween.parallel().tween_property(left_arm, "rotation_degrees", Vector3.ZERO, 0.3)

func _stop_tween() -> void:
	if _active_tween and _active_tween.is_running():
		_active_tween.kill()
