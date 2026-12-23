extends Node3D

const MODEL_PATH := "res://assets/characters/teacher.glb"
const CAMERA_FOV := 32.0
const UPPER_BODY_FRACTION := 0.58

var teacher: Node3D
var animation_player: AnimationPlayer
var camera: Camera3D

func _ready() -> void:
	_build_stage()
	_build_teacher()
	if teacher != null and animation_player != null:
		_frame_upper_body()
		_play_idle()

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.055, 0.075, 0.105)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.76, 0.81, 0.92)
	environment.ambient_light_energy = 0.85
	world.environment = environment
	add_child(world)

	camera = Camera3D.new()
	camera.fov = CAMERA_FOV
	camera.current = true
	add_child(camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-28.0, -22.0, 0.0)
	key_light.light_energy = 1.35
	add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-1.8, 2.0, 2.0)
	fill_light.light_energy = 0.55
	fill_light.omni_range = 7.0
	add_child(fill_light)

	# Classroom board sits behind the teacher; no demo controls are shown.
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(4.8, 2.7, 0.12)
	board.mesh = board_mesh
	board.position = Vector3(0.0, 1.55, -1.65)
	var board_material := StandardMaterial3D.new()
	board_material.albedo_color = Color(0.055, 0.105, 0.115)
	board_material.roughness = 0.88
	board.material_override = board_material
	add_child(board)

	var frame := MeshInstance3D.new()
	var frame_mesh := BoxMesh.new()
	frame_mesh.size = Vector3(4.95, 2.85, 0.08)
	frame.mesh = frame_mesh
	frame.position = Vector3(0.0, 1.55, -1.73)
	var frame_material := StandardMaterial3D.new()
	frame_material.albedo_color = Color(0.24, 0.16, 0.10)
	frame.material_override = frame_material
	add_child(frame)
	# Put the board surface in front of its frame.
	board.position.z = -1.67

func _build_teacher() -> void:
	if not ResourceLoader.exists(MODEL_PATH):
		push_error("Avatar demo cannot find " + MODEL_PATH)
		return
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Avatar demo failed to load teacher.glb")
		return
	teacher = packed.instantiate() as Node3D
	if teacher == null:
		push_error("Teacher GLB root is not Node3D")
		return
	teacher.name = "TeacherCharacter"
	add_child(teacher)
	teacher.position = Vector3.ZERO
	teacher.rotation = Vector3(0.0, PI, 0.0)

	var players := teacher.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		push_error("Teacher GLB has no AnimationPlayer")
		teacher = null
		return
	animation_player = players[0] as AnimationPlayer
	animation_player.animation_finished.connect(_on_animation_finished)
	print("AVATAR_CLASSROOM_READY | bones=%d | clips=%d" % [
		_find_skeleton_bones(), animation_player.get_animation_list().size()
	])

func _frame_upper_body() -> void:
	var found_mesh := false
	var combined := AABB()
	for node in teacher.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := node as MeshInstance3D
		if mesh_instance.mesh == null:
			continue
		var world_bounds: AABB = mesh_instance.global_transform * mesh_instance.mesh.get_aabb()
		if not found_mesh:
			combined = world_bounds
			found_mesh = true
		else:
			combined = combined.merge(world_bounds)
	if not found_mesh or combined.size.y <= 0.0:
		camera.position = Vector3(0.0, 1.35, 2.7)
		camera.look_at(Vector3(0.0, 1.35, 0.0), Vector3.UP)
		return

	# Frame the face, shoulders and upper chest, like a recorded classroom lesson.
	var focus_y := combined.position.y + combined.size.y * 0.76
	var visible_height := combined.size.y * UPPER_BODY_FRACTION
	var distance := visible_height / (2.0 * tan(deg_to_rad(CAMERA_FOV * 0.5)))
	distance = maxf(distance * 1.12, combined.size.x * 0.72)
	camera.position = Vector3(0.0, focus_y, distance)
	camera.look_at(Vector3(0.0, focus_y, 0.0), Vector3.UP)

func _play_idle() -> void:
	if animation_player == null or not animation_player.has_animation("Idle"):
		return
	animation_player.play("Idle")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"Idle":
		_play_idle()

func _find_skeleton_bones() -> int:
	var skeletons := teacher.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return 0
	return (skeletons[0] as Skeleton3D).get_bone_count()
