extends Node3D

# Fixed teaching studio prototype with touch-first controls.
var board_text: Label3D
var board_writer: BoardWriter
var teacher_actions: TeacherActions
var lesson_player: LessonPlayer
var status_label: Label
var teacher_model: Node3D

func _ready() -> void:
	_build_lighting()
	_build_room()
	_build_board()
	_build_teacher()
	_connect_demo_systems()
	_build_lesson_overlay()

func _material(color: Color, roughness: float = 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, node_name: String) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	item.mesh = mesh
	item.position = pos
	item.material_override = mat
	parent.add_child(item)
	return item

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, node_name: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _mesh(parent, mesh, pos, _material(color), node_name)

func _sphere(parent: Node3D, radius: float, pos: Vector3, color: Color, node_name: String) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return _mesh(parent, mesh, pos, _material(color), node_name)

func _build_lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.11)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.75)
	env.ambient_light_energy = 0.7
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -25, 0)
	sun.light_energy = 1.25
	add_child(sun)

func _build_room() -> void:
	_box(self, Vector3(15, 0.25, 10), Vector3(0, -0.15, 0), Color(0.16, 0.19, 0.24), "Floor")
	_box(self, Vector3(15, 7, 0.2), Vector3(0, 3.35, -4.8), Color(0.10, 0.13, 0.18), "BackWall")
	_box(self, Vector3(0.2, 7, 10), Vector3(-7.4, 3.35, 0), Color(0.12, 0.15, 0.20), "LeftWall")
	_box(self, Vector3(0.2, 7, 10), Vector3(7.4, 3.35, 0), Color(0.12, 0.15, 0.20), "RightWall")
	var camera := Camera3D.new()
	camera.name = "StudioCamera"
	camera.fov = 34.0
	camera.position = Vector3(0, 2.0, 7.0)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0, 1.75, -1.8), Vector3.UP)

func _build_board() -> void:
	_box(self, Vector3(7.0, 3.9, 0.18), Vector3(0.2, 3.05, -4.55), Color(0.035, 0.055, 0.075), "SmartBoardFrame")
	_box(self, Vector3(6.72, 3.62, 0.06), Vector3(0.2, 3.05, -4.43), Color(0.78, 0.84, 0.87), "SmartBoardSurface")
	board_text = Label3D.new()
	board_text.name = "BoardTitle"
	board_text.text = "OFFLINE 3D TEACHER STUDIO\n\nLesson board ready"
	board_text.font_size = 48
	board_text.pixel_size = 0.006
	board_text.modulate = Color(0.06, 0.10, 0.15)
	board_text.position = Vector3(-2.75, 4.0, -4.38)
	add_child(board_text)

func _build_teacher() -> void:
	# Keep a hidden fallback only for diagnostics; the visible teacher is the selected GLB.
	var fallback := Node3D.new()
	fallback.name = "TeacherPlaceholder"
	fallback.position = Vector3(0, 0, -1.8)
	add_child(fallback)
	var model_loader := TeacherModelLoader.new()
	model_loader.name = "TeacherModelLoader"
	add_child(model_loader)
	teacher_model = model_loader.load_model(fallback)
	if teacher_model == null:
		fallback.visible = true
		fallback.position = Vector3(0, 0, -1.8)
		push_warning("Using geometric fallback because the Gentleman GLB could not load.")
		return

	teacher_model.position = Vector3(0, 0, -1.8)
	teacher_model.rotation = Vector3(0, PI, 0)
	teacher_model.scale = Vector3.ONE
	_frame_teacher_closeup()

func _frame_teacher_closeup() -> void:
	var camera := get_node_or_null("StudioCamera") as Camera3D
	if camera == null or teacher_model == null:
		return
	var found_mesh := false
	var combined := AABB()
	for node in teacher_model.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		if mesh_node.mesh == null:
			continue
		var bounds: AABB = mesh_node.global_transform * mesh_node.get_aabb()
		if not found_mesh:
			combined = bounds
			found_mesh = true
		else:
			combined = combined.merge(bounds)
	if not found_mesh or combined.size.y <= 0.0:
		camera.position = Vector3(0, 2.0, 7.0)
		camera.look_at(Vector3(0, 1.75, -1.8), Vector3.UP)
		return

	# A classroom-video crop: face, shoulders and upper chest, not full body.
	var focus_y := combined.position.y + combined.size.y * 0.77
	var frame_height := combined.size.y * 0.56
	var distance := frame_height / (2.0 * tan(deg_to_rad(camera.fov * 0.5)))
	distance = maxf(distance * 1.18, combined.size.x * 0.78)
	camera.position = Vector3(0.0, focus_y, -1.8 + distance)
	camera.look_at(Vector3(0.0, focus_y, -1.8), Vector3.UP)

func _build_lesson_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.name = "LessonOverlay"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	status_label = Label.new()
	status_label.name = "LessonSubtitle"
	status_label.anchor_left = 0.08
	status_label.anchor_right = 0.92
	status_label.anchor_top = 0.82
	status_label.anchor_bottom = 0.96
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_font_size_override("font_size", 24)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	status_label.text = "आपका शिक्षक तैयार है।"
	root.add_child(status_label)

func _connect_demo_systems() -> void:
	board_writer = get_node_or_null("BoardWriter") as BoardWriter
	var teacher := teacher_model if teacher_model else get_node_or_null("TeacherPlaceholder") as Node3D
	if teacher:
		teacher_actions = TeacherActions.new()
		teacher_actions.name = "TeacherActions"
		add_child(teacher_actions)
		teacher_actions.setup(teacher)
	lesson_player = LessonPlayer.new()
	lesson_player.name = "LessonPlayer"
	lesson_player.board_label = board_text
	lesson_player.teacher_actions = teacher_actions
	add_child(lesson_player)
	lesson_player.lesson_status.connect(_set_status)

func _build_mobile_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TouchControls"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.name = "ControlPanel"
	panel.anchor_left = 0.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 12
	panel.offset_right = -12
	panel.offset_top = -142
	panel.offset_bottom = -10
	root.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 7)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "TEACHER STUDIO  •  TOUCH CONTROLS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)

	var input_row := HBoxContainer.new()
	layout.add_child(input_row)
	var text_input := LineEdit.new()
	text_input.placeholder_text = "Board par likhne ke liye text"
	text_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_input.custom_minimum_size.y = 38
	input_row.add_child(text_input)
	var show_button := Button.new()
	show_button.text = "Board Text"
	show_button.custom_minimum_size = Vector2(105, 38)
	input_row.add_child(show_button)
	show_button.pressed.connect(_show_board_text.bind(text_input))

	var action_row := HBoxContainer.new()
	layout.add_child(action_row)
	_add_button(action_row, "▶ Write Demo", _play_demo)
	_add_button(action_row, "Clear", _clear_board)
	_add_button(action_row, "Camera", _face_camera)
	_add_button(action_row, "Board", _look_at_board)
	_add_button(action_row, "Point", _point_to_board)
	_add_button(action_row, "Talk", _play_teacher_talk)
	_add_button(action_row, "Wave", _play_teacher_wave)
	_add_button(action_row, "Idle", _play_teacher_idle)

	var lesson_row := HBoxContainer.new()
	layout.add_child(lesson_row)
	_add_button(lesson_row, "Load Demo Lesson", _load_demo_lesson)
	_add_button(lesson_row, "▶ Lesson", _play_lesson)
	_add_button(lesson_row, "Pause", _pause_lesson)
	_add_button(lesson_row, "Stop", _stop_lesson)

	status_label = Label.new()
	status_label.text = "Teacher GLB loaded • Idle animation" if teacher_model else "Teacher GLB missing: add assets/characters/teacher.glb"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 11)
	layout.add_child(status_label)

func _add_button(parent: HBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 38
	parent.add_child(button)
	button.pressed.connect(callback)

func _show_board_text(input: LineEdit) -> void:
	var value := input.text.strip_edges()
	if value.is_empty():
		status_label.text = "Pehle board ke liye text likho."
		return
	board_text.text = value
	status_label.text = "Board text update hua. Ye abhi simple text display hai."

func _play_demo() -> void:
	if board_writer:
		board_writer.play_demo_lesson()
		_look_at_board()
		status_label.text = "Authored demo strokes chal rahe hain."

func _clear_board() -> void:
	if board_writer:
		board_writer.clear_board()
	board_text.text = ""
	status_label.text = "Board clear ho gaya."

func _face_camera() -> void:
	if teacher_actions:
		teacher_actions.face_camera()

func _look_at_board() -> void:
	if teacher_actions:
		teacher_actions.look_at_board()

func _point_to_board() -> void:
	if teacher_actions:
		teacher_actions.point_to_board()

func _play_teacher_talk() -> void:
	if teacher_actions:
		teacher_actions.play_talk()

func _play_teacher_wave() -> void:
	if teacher_actions:
		teacher_actions.play_wave()

func _play_teacher_idle() -> void:
	if teacher_actions:
		teacher_actions.play_idle()

func _load_demo_lesson() -> void:
	if lesson_player and lesson_player.load_lesson_file("res://lessons/demo_lesson.json"):
		status_label.text = "Demo lesson load ho gayi."

func _play_lesson() -> void:
	if lesson_player:
		lesson_player.play()

func _pause_lesson() -> void:
	if lesson_player:
		lesson_player.pause()

func _stop_lesson() -> void:
	if lesson_player:
		lesson_player.stop()
		status_label.text = "Lesson stop ho gayi."

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message
