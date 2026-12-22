extends Node3D

const MODEL_PATH := "res://assets/characters/teacher.glb"
const CAMERA_POSITION := Vector3(0.0, 1.45, 4.2)

var teacher: Node3D
var animation_player: AnimationPlayer
var status_label: Label
var current_action := "Idle"

const ACTIONS := {
	"Idle": "Idle",
	"Talk": "Talk with gestures",
	"Walk": "Walk",
	"Wave": "Wave",
	"Point": "Point at the board",
	"Write": "Write on the board",
	"Laugh": "Laugh",
	"Cry": "Cry"
}

func _ready() -> void:
	_build_stage()
	_build_teacher()
	_build_ui()

func _build_stage() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.075, 0.095, 0.13)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.9)
	environment.ambient_light_energy = 0.8
	world.environment = environment
	add_child(world)

	var camera := Camera3D.new()
	camera.position = CAMERA_POSITION
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
	camera.current = true
	add_child(camera)

	var key_light := DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-35.0, -25.0, 0.0)
	key_light.light_energy = 1.5
	add_child(key_light)

	var fill_light := OmniLight3D.new()
	fill_light.position = Vector3(-2.0, 2.4, 2.0)
	fill_light.light_energy = 0.65
	fill_light.omni_range = 8.0
	add_child(fill_light)

	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(12.0, 12.0)
	floor_mesh.mesh = plane
	floor_mesh.position.y = -0.03
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.13, 0.16, 0.21)
	floor_material.roughness = 0.9
	floor_mesh.material_override = floor_material
	add_child(floor_mesh)

func _build_teacher() -> void:
	if not ResourceLoader.exists(MODEL_PATH):
		_set_status("ERROR: teacher.glb missing")
		push_error("Avatar demo cannot find " + MODEL_PATH)
		return
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		_set_status("ERROR: GLB did not load as PackedScene")
		push_error("Avatar demo failed to load teacher.glb")
		return
	teacher = packed.instantiate() as Node3D
	if teacher == null:
		_set_status("ERROR: GLB root is not Node3D")
		return
	teacher.name = "TeacherCharacter"
	add_child(teacher)
	teacher.position = Vector3.ZERO
	teacher.rotation = Vector3(0.0, PI, 0.0)

	var players := teacher.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		_set_status("ERROR: AnimationPlayer missing")
		push_error("Teacher GLB has no AnimationPlayer")
		return
	animation_player = players[0] as AnimationPlayer
	_play_action("Idle")
	print("AVATAR_DEMO_READY | bones=%d | clips=%d" % [
		_find_skeleton_bones(), animation_player.get_animation_list().size()
	])

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.02
	panel.anchor_top = 0.03
	panel.anchor_right = 0.98
	panel.anchor_bottom = 0.20
	layer.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	panel.add_child(layout)

	status_label = Label.new()
	status_label.text = "Teacher Demo • Idle"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(status_label)

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 6)
	layout.add_child(buttons)

	for action_name in ACTIONS.keys():
		var button := Button.new()
		button.text = action_name
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_on_action_pressed.bind(action_name))
		buttons.add_child(button)

func _on_action_pressed(action_name: String) -> void:
	_play_action(action_name)

func _play_action(action_name: String) -> void:
	if animation_player == null:
		return
	var clip_name: String = ACTIONS.get(action_name, "Idle")
	if not animation_player.has_animation(clip_name):
		_set_status("Missing clip: " + clip_name)
		push_warning("Animation clip not found: " + clip_name)
		return
	animation_player.play(clip_name)
	current_action = action_name
	_set_status("Teacher Demo • " + action_name)

func _find_skeleton_bones() -> int:
	var skeletons := teacher.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return 0
	return (skeletons[0] as Skeleton3D).get_bone_count()

func _set_status(value: String) -> void:
	if status_label:
		status_label.text = value
	print(value)
