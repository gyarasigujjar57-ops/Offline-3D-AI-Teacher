extends Node3D

const MODEL_PATH := "res://assets/characters/teacher.glb"
const CAMERA_FOV := 32.0
const UPPER_BODY_FRACTION := 0.58

var teacher: Node3D
var animation_player: AnimationPlayer
var camera: Camera3D
var teacher_voice: AndroidTeacherVoice
var voice_input: LineEdit
var voice_button: Button
var voice_status: Label
var lip_sync: TeacherLipSync
var spoken_text := ""

func _ready() -> void:
	_build_stage()
	_build_teacher()
	_setup_teacher_lip_sync()
	if teacher != null and animation_player != null:
		_frame_upper_body()
		_play_idle()
	_build_voice_controls()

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


func _build_voice_controls() -> void:
	teacher_voice = AndroidTeacherVoice.new()
	teacher_voice.speech_started.connect(_on_teacher_speech_started)
	teacher_voice.speech_range_started.connect(_on_teacher_speech_range_started)
	teacher_voice.speech_completed.connect(_on_teacher_speech_completed)
	teacher_voice.speech_error.connect(_on_teacher_speech_error)
	teacher_voice.ready_changed.connect(_on_teacher_voice_ready)
	var layer := CanvasLayer.new()
	layer.name = "TeacherVoiceControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.04
	panel.anchor_top = 0.04
	panel.anchor_right = 0.96
	panel.anchor_bottom = 0.19
	layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	panel.add_child(layout)
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	voice_input = LineEdit.new()
	voice_input.text = "नमस्ते! आज हम नया पाठ पढ़ेंगे।"
	voice_input.placeholder_text = "शिक्षक के बोलने के लिए हिंदी पाठ लिखें…"
	voice_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(voice_input)
	voice_button = Button.new()
	voice_button.text = "बुलवाएँ"
	voice_button.disabled = not teacher_voice.is_ready()
	voice_button.pressed.connect(_speak_teacher_text)
	controls.add_child(voice_button)
	var stop_button := Button.new()
	stop_button.text = "रोकें"
	stop_button.pressed.connect(_stop_teacher_text)
	controls.add_child(stop_button)
	voice_status = Label.new()
	voice_status.text = _voice_status_text()
	layout.add_child(voice_status)

func _voice_status_text() -> String:
	if not teacher_voice.is_available():
		return "इस Android build में Hindi TTS bridge उपलब्ध नहीं है।"
	return "Hindi TTS तैयार है।" if teacher_voice.is_ready() else "Hindi TTS engine/voice तैयार होने की प्रतीक्षा…"

func _speak_teacher_text() -> void:
	if teacher_voice == null or voice_input == null or not teacher_voice.speak(voice_input.text):
		_set_voice_status("Hindi TTS तैयार नहीं है या पाठ खाली है। Android TTS settings जाँचें।")
	else:
		spoken_text = voice_input.text
		if lip_sync:
			lip_sync.set_viseme("sil", 0.0)
		_set_voice_status("शिक्षक की आवाज़ शुरू हो रही है…")

func _stop_teacher_text() -> void:
	if teacher_voice:
		teacher_voice.stop()
	if lip_sync:
		lip_sync.stop()
	_play_idle()
	_set_voice_status("आवाज़ रोक दी गई।")

func _on_teacher_speech_started() -> void:
	_play_talk()
	_set_voice_status("शिक्षक बोल रहे हैं।")

func _on_teacher_speech_completed() -> void:
	if lip_sync:
		lip_sync.stop()
	_play_idle()
	_set_voice_status("बोलना पूरा हुआ।")

func _on_teacher_speech_error(message: String) -> void:
	if lip_sync:
		lip_sync.stop()
	_play_idle()
	_set_voice_status(message)

func _on_teacher_voice_ready(is_ready: bool) -> void:
	if voice_button:
		voice_button.disabled = not is_ready
	_set_voice_status("Hindi TTS तैयार है।" if is_ready else "Hindi TTS voice उपलब्ध नहीं है। Android TTS settings जाँचें।")

func _set_voice_status(message: String) -> void:
	if voice_status:
		voice_status.text = message

func _play_talk() -> void:
	if animation_player == null:
		return
	for candidate in ["Talk", "Talk with gestures"]:
		if animation_player.has_animation(candidate):
			animation_player.play(candidate, 0.18)
			return

func _exit_tree() -> void:
	if teacher_voice:
		teacher_voice.stop()


func _setup_teacher_lip_sync() -> void:
	if teacher == null:
		return
	lip_sync = TeacherLipSync.new()
	lip_sync.name = "TeacherLipSync"
	add_child(lip_sync)
	if not lip_sync.setup(teacher):
		push_warning("Teacher viseme morph targets were not found; scripted mouth movement is unavailable.")

func _on_teacher_speech_range_started(start_index: int, end_index: int) -> void:
	if lip_sync == null or spoken_text.is_empty():
		return
	var safe_start := clampi(start_index, 0, spoken_text.length())
	var safe_end := clampi(end_index, safe_start, spoken_text.length())
	var spoken_piece := spoken_text.substr(safe_start, safe_end - safe_start)
	var viseme := _hindi_piece_to_viseme(spoken_piece)
	lip_sync.set_viseme(viseme, 0.82)

func _hindi_piece_to_viseme(piece: String) -> String:
	if piece.strip_edges().is_empty():
		return "sil"
	for character in piece:
		if character in ["प", "ब", "म", "फ", "व"]:
			return "PP" if character in ["प", "ब", "म"] else "FF"
		if character in ["क", "ख", "ग", "घ"]:
			return "kk"
		if character in ["च", "छ", "ज", "झ"]:
			return "CH"
		if character in ["श", "ष", "स", "ह"]:
			return "SS"
		if character in ["र"]:
			return "RR"
		if character in ["त", "थ", "द", "ध", "ट", "ठ", "ड", "ढ"]:
			return "DD"
		if character in ["न", "ण", "ल"]:
			return "nn"
		if character in ["आ", "ा", "अ", "ा"]:
			return "aa"
		if character in ["इ", "ई", "ि", "ी", "ए", "े", "ऐ", "ै"]:
			return "I"
		if character in ["उ", "ऊ", "ु", "ू"]:
			return "U"
		if character in ["ओ", "ो", "औ", "ौ"]:
			return "O"
	return "aa"
