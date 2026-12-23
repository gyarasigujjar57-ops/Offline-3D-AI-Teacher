extends Node
class_name TeacherRigController

# Procedural fallback controller for the Gentleman humanoid rig.
# These are authored pose offsets, not baked mocap clips. Bone-axis calibration
# must be checked in Godot before treating the motions as final.

var skeleton: Skeleton3D
var _bone_ids: Dictionary = {}
var _base_rotations: Dictionary = {}
var _base_positions: Dictionary = {}
var _action := "idle"
var _time := 0.0
var _ready_rig := false
var _head_direction := Vector3.ZERO
var _head_direction_target := Vector3.ZERO

const HEAD_DIRECTIONS := {
	"camera": Vector3.ZERO,
	"board": Vector3(-5.0, -22.0, 0.0),
	"left": Vector3(0.0, 18.0, 0.0),
	"right": Vector3(0.0, -18.0, 0.0),
	"up": Vector3(-12.0, 0.0, 0.0),
	"down": Vector3(12.0, 0.0, 0.0)
}

const BONE_NAMES := [
	"Hips", "Spine", "Spine1", "Spine2",
	"Neck", "Head", "Jaw",
	"LeftArm", "LeftForeArm", "LeftHand",
	"RightArm", "RightForeArm", "RightHand",
	"LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"
]

func setup(model_root: Node3D) -> bool:
	var skeleton_nodes := model_root.find_children("*", "Skeleton3D", true, false)
	if skeleton_nodes.is_empty():
		push_warning("TeacherRigController: no Skeleton3D found in imported model.")
		return false

	skeleton = skeleton_nodes[0] as Skeleton3D
	_bone_ids.clear()
	_base_rotations.clear()
	_base_positions.clear()

	for bone_name in BONE_NAMES:
		var bone_id := skeleton.find_bone(bone_name)
		if bone_id >= 0:
			_bone_ids[bone_name] = bone_id
			_base_rotations[bone_id] = skeleton.get_bone_pose_rotation(bone_id)
			_base_positions[bone_id] = skeleton.get_bone_pose_position(bone_id)

	_ready_rig = _bone_ids.has("Head") and _bone_ids.has("Jaw")
	if not _ready_rig:
		print("TeacherRigController: procedural fallback unavailable for this skeleton; imported animation clips remain enabled.")
		return false

	set_action("idle")
	return true

func set_head_direction(direction_name: String) -> bool:
	var key := direction_name.to_lower()
	if not HEAD_DIRECTIONS.has(key):
		return false
	_head_direction_target = HEAD_DIRECTIONS[key]
	return true

func set_action(action_name: String) -> void:
	var allowed := ["idle", "talk", "wave", "point", "write", "think", "walk", "neutral"]
	_action = action_name.to_lower() if allowed.has(action_name.to_lower()) else "idle"
	_time = 0.0

func _process(delta: float) -> void:
	if not _ready_rig:
		return
	_time += delta
	_head_direction = _head_direction.lerp(_head_direction_target, clampf(delta * 6.0, 0.0, 1.0))
	var offsets: Dictionary = {}

	match _action:
		"idle":
			_add(offsets, "Spine2", Vector3(0.0, 0.0, sin(_time * 1.5) * 1.0))
			_add(offsets, "Head", Vector3(sin(_time * 0.8) * 1.2, 0.0, 0.0))
		"talk":
			_add(offsets, "Spine2", Vector3(0.0, 0.0, sin(_time * 2.0) * 1.5))
			_add(offsets, "Head", Vector3(sin(_time * 2.8) * 1.8, 0.0, 0.0))
			_add(offsets, "Jaw", Vector3(sin(_time * 13.0) * 7.0, 0.0, 0.0))
		"wave":
			_add(offsets, "RightArm", Vector3(0.0, 0.0, -48.0))
			_add(offsets, "RightForeArm", Vector3(0.0, 0.0, -72.0 + sin(_time * 6.0) * 22.0))
			_add(offsets, "RightHand", Vector3(0.0, 0.0, sin(_time * 6.0) * 12.0))
		"point":
			_add(offsets, "RightArm", Vector3(0.0, 0.0, -34.0))
			_add(offsets, "RightForeArm", Vector3(0.0, 0.0, -22.0))
			_add(offsets, "RightHand", Vector3(0.0, 0.0, -8.0))
			_add(offsets, "Head", Vector3(0.0, -8.0, 0.0))
		"write":
			_add(offsets, "RightArm", Vector3(0.0, 0.0, -28.0))
			_add(offsets, "RightForeArm", Vector3(0.0, 0.0, -58.0 + sin(_time * 5.0) * 7.0))
			_add(offsets, "RightHand", Vector3(0.0, 0.0, sin(_time * 5.0) * 9.0))
			_add(offsets, "Head", Vector3(-7.0, -10.0, 0.0))
		"think":
			_add(offsets, "Head", Vector3(-8.0, 0.0, 8.0))
			_add(offsets, "RightArm", Vector3(0.0, 0.0, -24.0))
			_add(offsets, "RightForeArm", Vector3(0.0, 0.0, -92.0))
		"walk":
			var stride := sin(_time * 7.0) * 22.0
			_add(offsets, "LeftUpLeg", Vector3(stride, 0.0, 0.0))
			_add(offsets, "RightUpLeg", Vector3(-stride, 0.0, 0.0))
			_add(offsets, "LeftLeg", Vector3(maxf(0.0, -stride) * 0.7, 0.0, 0.0))
			_add(offsets, "RightLeg", Vector3(maxf(0.0, stride) * 0.7, 0.0, 0.0))
			_add(offsets, "LeftArm", Vector3(-stride * 0.45, 0.0, 0.0))
			_add(offsets, "RightArm", Vector3(stride * 0.45, 0.0, 0.0))
			_add(offsets, "Spine", Vector3(0.0, 0.0, absf(sin(_time * 14.0)) * 1.2))
		_:
			pass

	if _bone_ids.has("Head"):
		var head_id: int = _bone_ids["Head"]
		var current_head_offset: Quaternion = offsets.get(head_id, Quaternion.IDENTITY)
		var gaze_offset := Quaternion.from_euler(Vector3(deg_to_rad(_head_direction.x), deg_to_rad(_head_direction.y), deg_to_rad(_head_direction.z)))
		offsets[head_id] = current_head_offset * gaze_offset

	for bone_id in _base_rotations.keys():
		var base_rotation: Quaternion = _base_rotations[bone_id]
		var offset: Quaternion = offsets.get(bone_id, Quaternion.IDENTITY)
		skeleton.set_bone_pose_rotation(bone_id, base_rotation * offset)
		if bone_id == _bone_ids.get("Hips", -1) and _action == "walk":
			var base_position: Vector3 = _base_positions[bone_id]
			skeleton.set_bone_pose_position(bone_id, base_position + Vector3.UP * absf(sin(_time * 14.0)) * 0.018)
		else:
			skeleton.set_bone_pose_position(bone_id, _base_positions[bone_id])

func reset_pose() -> void:
	_head_direction_target = Vector3.ZERO
	_head_direction = Vector3.ZERO
	if not _ready_rig:
		return
	for bone_id in _base_rotations.keys():
		skeleton.set_bone_pose_rotation(bone_id, _base_rotations[bone_id])
		skeleton.set_bone_pose_position(bone_id, _base_positions[bone_id])

func _add(offsets: Dictionary, bone_name: String, euler_degrees: Vector3) -> void:
	if not _bone_ids.has(bone_name):
		return
	var bone_id: int = _bone_ids[bone_name]
	offsets[bone_id] = Quaternion.from_euler(Vector3(
		deg_to_rad(euler_degrees.x),
		deg_to_rad(euler_degrees.y),
		deg_to_rad(euler_degrees.z)
	))
