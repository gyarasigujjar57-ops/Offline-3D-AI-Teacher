extends Node
class_name TeacherRigController

# Procedural fallback controller for the Business_Male_06 Rocketbox rig.
# These are authored pose offsets, not baked mocap clips. Bone-axis calibration
# must be checked in Godot before treating the motions as final.

var skeleton: Skeleton3D
var _bone_ids: Dictionary = {}
var _base_rotations: Dictionary = {}
var _base_positions: Dictionary = {}
var _action := "idle"
var _time := 0.0
var _ready_rig := false

const BONE_NAMES := [
	"Bip01 Pelvis", "Bip01 Spine", "Bip01 Spine1", "Bip01 Spine2",
	"Bip01 Neck", "Bip01 Head", "Bip01 MJaw",
	"Bip01 L UpperArm", "Bip01 L Forearm", "Bip01 L Hand",
	"Bip01 R UpperArm", "Bip01 R Forearm", "Bip01 R Hand",
	"Bip01 L Thigh", "Bip01 L Calf", "Bip01 R Thigh", "Bip01 R Calf"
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

	_ready_rig = _bone_ids.has("Bip01 Head") and _bone_ids.has("Bip01 MJaw")
	if not _ready_rig:
		print("TeacherRigController: procedural fallback unavailable for this skeleton; imported animation clips remain enabled.")
		return false

	set_action("idle")
	return true

func set_action(action_name: String) -> void:
	var allowed := ["idle", "talk", "wave", "point", "write", "think", "walk", "neutral"]
	_action = action_name.to_lower() if allowed.has(action_name.to_lower()) else "idle"
	_time = 0.0

func _process(delta: float) -> void:
	if not _ready_rig:
		return
	_time += delta
	var offsets: Dictionary = {}

	match _action:
		"idle":
			_add(offsets, "Bip01 Spine2", Vector3(0.0, 0.0, sin(_time * 1.5) * 1.0))
			_add(offsets, "Bip01 Head", Vector3(sin(_time * 0.8) * 1.2, 0.0, 0.0))
		"talk":
			_add(offsets, "Bip01 Spine2", Vector3(0.0, 0.0, sin(_time * 2.0) * 1.5))
			_add(offsets, "Bip01 Head", Vector3(sin(_time * 2.8) * 1.8, 0.0, 0.0))
			_add(offsets, "Bip01 MJaw", Vector3(sin(_time * 13.0) * 7.0, 0.0, 0.0))
		"wave":
			_add(offsets, "Bip01 R UpperArm", Vector3(0.0, 0.0, -48.0))
			_add(offsets, "Bip01 R Forearm", Vector3(0.0, 0.0, -72.0 + sin(_time * 6.0) * 22.0))
			_add(offsets, "Bip01 R Hand", Vector3(0.0, 0.0, sin(_time * 6.0) * 12.0))
		"point":
			_add(offsets, "Bip01 R UpperArm", Vector3(0.0, 0.0, -34.0))
			_add(offsets, "Bip01 R Forearm", Vector3(0.0, 0.0, -22.0))
			_add(offsets, "Bip01 R Hand", Vector3(0.0, 0.0, -8.0))
			_add(offsets, "Bip01 Head", Vector3(0.0, -8.0, 0.0))
		"write":
			_add(offsets, "Bip01 R UpperArm", Vector3(0.0, 0.0, -28.0))
			_add(offsets, "Bip01 R Forearm", Vector3(0.0, 0.0, -58.0 + sin(_time * 5.0) * 7.0))
			_add(offsets, "Bip01 R Hand", Vector3(0.0, 0.0, sin(_time * 5.0) * 9.0))
			_add(offsets, "Bip01 Head", Vector3(-7.0, -10.0, 0.0))
		"think":
			_add(offsets, "Bip01 Head", Vector3(-8.0, 0.0, 8.0))
			_add(offsets, "Bip01 R UpperArm", Vector3(0.0, 0.0, -24.0))
			_add(offsets, "Bip01 R Forearm", Vector3(0.0, 0.0, -92.0))
		"walk":
			var stride := sin(_time * 7.0) * 22.0
			_add(offsets, "Bip01 L Thigh", Vector3(stride, 0.0, 0.0))
			_add(offsets, "Bip01 R Thigh", Vector3(-stride, 0.0, 0.0))
			_add(offsets, "Bip01 L Calf", Vector3(maxf(0.0, -stride) * 0.7, 0.0, 0.0))
			_add(offsets, "Bip01 R Calf", Vector3(maxf(0.0, stride) * 0.7, 0.0, 0.0))
			_add(offsets, "Bip01 L UpperArm", Vector3(-stride * 0.45, 0.0, 0.0))
			_add(offsets, "Bip01 R UpperArm", Vector3(stride * 0.45, 0.0, 0.0))
			_add(offsets, "Bip01 Spine", Vector3(0.0, 0.0, absf(sin(_time * 14.0)) * 1.2))
		_:
			pass

	for bone_id in _base_rotations.keys():
		var base_rotation: Quaternion = _base_rotations[bone_id]
		var offset: Quaternion = offsets.get(bone_id, Quaternion.IDENTITY)
		skeleton.set_bone_pose_rotation(bone_id, base_rotation * offset)
		if bone_id == _bone_ids.get("Bip01 Pelvis", -1) and _action == "walk":
			var base_position: Vector3 = _base_positions[bone_id]
			skeleton.set_bone_pose_position(bone_id, base_position + Vector3.UP * absf(sin(_time * 14.0)) * 0.018)
		else:
			skeleton.set_bone_pose_position(bone_id, _base_positions[bone_id])

func reset_pose() -> void:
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
