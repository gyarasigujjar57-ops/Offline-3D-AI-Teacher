extends Node
class_name TeacherLipSync

# Audio-amplitude jaw movement. This is not phoneme-accurate Hindi viseme sync.
# Supports either a jawOpen morph or the Business_Male_06 jaw bone.

var audio_player: AudioStreamPlayer
var spectrum: AudioEffectSpectrumAnalyzerInstance
var facial_meshes: Array[MeshInstance3D] = []
var jaw_indices: Array[int] = []
var jaw_skeleton: Skeleton3D
var jaw_bone_index := -1
var jaw_base_rotation := Quaternion.IDENTITY
var current_open := 0.0
var target_open := 0.0
var attack_speed := 22.0
var release_speed := 13.0
var gain := 7.5
var noise_gate := 0.012

func setup(model_root: Node3D, player: AudioStreamPlayer) -> bool:
	audio_player = player
	if model_root == null or audio_player == null:
		push_warning("TeacherLipSync: model or audio player is missing.")
		return false

	_find_face_meshes(model_root)
	_find_jaw_bone(model_root)
	if facial_meshes.is_empty() and jaw_bone_index < 0:
		push_warning("TeacherLipSync: no jawOpen blendshape or jaw bone was found.")
		return false

	var bus_index := _ensure_voice_bus()
	audio_player.bus = AudioServer.get_bus_name(bus_index)
	var analyzer := AudioEffectSpectrumAnalyzer.new()
	analyzer.buffer_length = 0.1
	analyzer.fft_size = AudioEffectSpectrumAnalyzer.FFT_SIZE_1024
	AudioServer.add_bus_effect(bus_index, analyzer)
	spectrum = AudioServer.get_bus_effect_instance(bus_index, 0) as AudioEffectSpectrumAnalyzerInstance
	return spectrum != null

func _ensure_voice_bus() -> int:
	var index := AudioServer.get_bus_index("TeacherVoice")
	if index >= 0:
		return index
	AudioServer.add_bus()
	index = AudioServer.get_bus_count() - 1
	AudioServer.set_bus_name(index, "TeacherVoice")
	AudioServer.set_bus_send(index, "Master")
	return index

func _find_face_meshes(root: Node) -> void:
	facial_meshes.clear()
	jaw_indices.clear()
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var jaw := -1
		for shape_index in range(mesh_node.mesh.get_blend_shape_count()):
			if str(mesh_node.mesh.get_blend_shape_name(shape_index)) == "jawOpen":
				jaw = shape_index
				break
		if jaw >= 0:
			facial_meshes.append(mesh_node)
			jaw_indices.append(jaw)

func _find_jaw_bone(root: Node) -> void:
	jaw_skeleton = null
	jaw_bone_index = -1
	for node in root.find_children("*", "Skeleton3D", true, false):
		var candidate := node as Skeleton3D
		var index := candidate.find_bone("Bip01 MJaw")
		if index >= 0:
			jaw_skeleton = candidate
			jaw_bone_index = index
			jaw_base_rotation = candidate.get_bone_pose_rotation(index)
			return

func _process(delta: float) -> void:
	if audio_player == null or spectrum == null or not audio_player.playing:
		target_open = 0.0
	else:
		var band := spectrum.get_magnitude_for_frequency_range(120.0, 3600.0)
		var level := band.length()
		target_open = clampf((level - noise_gate) * gain, 0.0, 0.82)

	var speed := attack_speed if target_open > current_open else release_speed
	current_open = move_toward(current_open, target_open, speed * delta)

	for i in range(facial_meshes.size()):
		facial_meshes[i].set_blend_shape_value(jaw_indices[i], current_open)

	if jaw_skeleton and jaw_bone_index >= 0:
		var jaw_offset := Quaternion(Vector3.RIGHT, deg_to_rad(current_open * 34.0))
		jaw_skeleton.set_bone_pose_rotation(jaw_bone_index, jaw_base_rotation * jaw_offset)

func stop() -> void:
	target_open = 0.0
	current_open = 0.0
	for i in range(facial_meshes.size()):
		facial_meshes[i].set_blend_shape_value(jaw_indices[i], 0.0)
	if jaw_skeleton and jaw_bone_index >= 0:
		jaw_skeleton.set_bone_pose_rotation(jaw_bone_index, jaw_base_rotation)
