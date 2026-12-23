extends Node3D

# Fixed teaching studio prototype with touch-first controls.
var board_text: Label3D
var board_writer: BoardWriter
var teacher_actions: TeacherActions
var lesson_player: LessonPlayer
var status_label: Label
var teacher_toggle_button: Button
var board_view_button: Button
var teacher_is_visible := true
var media_view_root: Control
var teacher_model: Node3D
var teacher_voice: AndroidTeacherVoice
var voice_input: LineEdit
var voice_button: Button
var voice_status: Label
var lip_sync: TeacherLipSync
var spoken_text := ""
var offline_ai: AndroidOfflineTeacherAI
var offline_store: TeacherStudyStore
var ai_question: LineEdit
var ai_ask_button: Button
var ai_status: Label
var ai_response := ""
var ai_segments := PackedStringArray()
var ai_segment_index := 0
var ai_segment_mode := false
var imported_pdf_pages: Array = []
var imported_page_index := 0
var pdf_page_status: Label

func _ready() -> void:
	_build_lighting()
	_build_room()
	_build_board()
	_build_teacher()
	_build_lesson_overlay()
	_build_lesson_media_viewer()
	_connect_demo_systems()
	_build_voice_controls()
	_build_pdf_page_controls()
	_build_offline_ai_controls()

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
	var board_media_layer := Node3D.new()
	board_media_layer.name = "BoardMediaLayer"
	board_media_layer.position = Vector3(0.2, 3.05, -4.34)
	add_child(board_media_layer)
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
		var bounds: AABB = mesh_node.global_transform * mesh_node.mesh.get_aabb()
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

	teacher_toggle_button = Button.new()
	teacher_toggle_button.name = "TeacherVisibilityToggle"
	teacher_toggle_button.text = "Teacher: ON"
	teacher_toggle_button.anchor_left = 0.72
	teacher_toggle_button.anchor_right = 0.86
	teacher_toggle_button.anchor_top = 0.015
	teacher_toggle_button.anchor_bottom = 0.075
	teacher_toggle_button.pressed.connect(_toggle_teacher_visibility)
	root.add_child(teacher_toggle_button)

	board_view_button = Button.new()
	board_view_button.name = "FullBoardView"
	board_view_button.text = "पूरा बोर्ड"
	board_view_button.anchor_left = 0.87
	board_view_button.anchor_right = 0.98
	board_view_button.anchor_top = 0.015
	board_view_button.anchor_bottom = 0.075
	board_view_button.pressed.connect(_show_full_board)
	root.add_child(board_view_button)

func _toggle_teacher_visibility() -> void:
	teacher_is_visible = not teacher_is_visible
	var teacher := teacher_model if teacher_model else get_node_or_null("TeacherPlaceholder") as Node3D
	if teacher:
		teacher.visible = teacher_is_visible
	if teacher_toggle_button:
		teacher_toggle_button.text = "Teacher: ON" if teacher_is_visible else "Teacher: OFF"
	if teacher_is_visible:
		_frame_teacher_closeup()
		if media_view_root:
			media_view_root.visible = true
	else:
		_show_full_board()

func _show_full_board() -> void:
	teacher_is_visible = false
	var teacher := teacher_model if teacher_model else get_node_or_null("TeacherPlaceholder") as Node3D
	if teacher:
		teacher.visible = false
	if teacher_toggle_button:
		teacher_toggle_button.text = "Teacher: OFF"
	if media_view_root:
		media_view_root.visible = false
	var camera := get_node_or_null("StudioCamera") as Camera3D
	if camera:
		camera.fov = 24.0
		camera.position = Vector3(0.2, 3.05, 5.4)
		camera.look_at(Vector3(0.2, 3.05, -4.43), Vector3.UP)

func _build_lesson_media_viewer() -> void:
	var layer := CanvasLayer.new()
	layer.name = "LessonMediaViewer"
	layer.layer = 2
	add_child(layer)
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	media_view_root = root

	var image_view := TextureRect.new()
	image_view.name = "LessonImage"
	image_view.anchor_left = 0.035
	image_view.anchor_top = 0.20
	image_view.anchor_right = 0.47
	image_view.anchor_bottom = 0.77
	image_view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image_view.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image_view.visible = false
	root.add_child(image_view)

	var page_label := Label.new()
	page_label.name = "MediaPageNumber"
	page_label.anchor_left = image_view.anchor_left
	page_label.anchor_right = image_view.anchor_right
	page_label.anchor_top = 0.155
	page_label.anchor_bottom = 0.195
	page_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	page_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	page_label.add_theme_font_size_override("font_size", 20)
	page_label.add_theme_color_override("font_color", Color.WHITE)
	page_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	page_label.visible = false
	root.add_child(page_label)

	var annotation_view := LessonAnnotationOverlay.new()
	annotation_view.name = "LessonAnnotations"
	annotation_view.anchor_left = image_view.anchor_left
	annotation_view.anchor_top = image_view.anchor_top
	annotation_view.anchor_right = image_view.anchor_right
	annotation_view.anchor_bottom = image_view.anchor_bottom
	annotation_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	annotation_view.visible = false
	root.add_child(annotation_view)

	var video_view := VideoStreamPlayer.new()
	video_view.name = "LessonVideo"
	video_view.anchor_left = 0.035
	video_view.anchor_top = 0.20
	video_view.anchor_right = 0.47
	video_view.anchor_bottom = 0.77
	video_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	video_view.visible = false
	root.add_child(video_view)

	var board_surface := ColorRect.new()
	board_surface.name = "BoardSideSurface"
	board_surface.anchor_left = 0.52
	board_surface.anchor_top = 0.20
	board_surface.anchor_right = 0.965
	board_surface.anchor_bottom = 0.77
	board_surface.color = Color(0.90, 0.93, 0.95)
	board_surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(board_surface)

	var board_side_label := Label.new()
	board_side_label.name = "BoardSideText"
	board_side_label.anchor_left = 0.55
	board_side_label.anchor_top = 0.23
	board_side_label.anchor_right = 0.94
	board_side_label.anchor_bottom = 0.74
	board_side_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	board_side_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	board_side_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	board_side_label.add_theme_font_size_override("font_size", 28)
	board_side_label.add_theme_color_override("font_color", Color(0.05, 0.08, 0.12))
	board_side_label.visible = false
	root.add_child(board_side_label)

func _connect_demo_systems() -> void:
	board_writer = get_node_or_null("BoardWriter") as BoardWriter
	var teacher := teacher_model if teacher_model else get_node_or_null("TeacherPlaceholder") as Node3D
	if teacher:
		lip_sync = TeacherLipSync.new()
		lip_sync.name = "TeacherLipSync"
		add_child(lip_sync)
		if not lip_sync.setup(teacher):
			push_warning("Teacher viseme morph targets were not found.")
		teacher_actions = TeacherActions.new()
		teacher_actions.name = "TeacherActions"
		add_child(teacher_actions)
		teacher_actions.setup(teacher)
	lesson_player = LessonPlayer.new()
	lesson_player.name = "LessonPlayer"
	lesson_player.board_label = board_text
	lesson_player.board_writer = board_writer
	lesson_player.teacher_actions = teacher_actions
	lesson_player.media_image = get_node_or_null("LessonMediaViewer/Root/LessonImage") as TextureRect
	lesson_player.media_video = get_node_or_null("LessonMediaViewer/Root/LessonVideo") as VideoStreamPlayer
	lesson_player.media_annotations = get_node_or_null("LessonMediaViewer/Root/LessonAnnotations") as LessonAnnotationOverlay
	lesson_player.media_page_label = get_node_or_null("LessonMediaViewer/Root/MediaPageNumber") as Label
	lesson_player.board_side_label = get_node_or_null("LessonMediaViewer/Root/BoardSideText") as Label
	lesson_player.board_side_surface = get_node_or_null("LessonMediaViewer/Root/BoardSideSurface") as ColorRect
	lesson_player.board_media_root = get_node_or_null("BoardMediaLayer") as Node3D
	add_child(lesson_player)
	lesson_player.lesson_status.connect(_set_status)

func _set_status(message: String) -> void:
	if status_label:
		status_label.text = message


func _build_voice_controls() -> void:
	teacher_voice = AndroidTeacherVoice.new()
	teacher_voice.speech_started.connect(_on_classroom_speech_started)
	teacher_voice.speech_range_started.connect(_on_classroom_speech_range_started)
	teacher_voice.speech_completed.connect(_on_classroom_speech_completed)
	teacher_voice.speech_error.connect(_on_classroom_speech_error)
	teacher_voice.ready_changed.connect(_on_classroom_voice_ready)
	var layer := CanvasLayer.new()
	layer.name = "ClassroomVoiceControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.04
	panel.anchor_top = 0.04
	panel.anchor_right = 0.96
	panel.anchor_bottom = 0.16
	layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 4)
	panel.add_child(layout)
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	voice_input = LineEdit.new()
	voice_input.placeholder_text = "यहाँ शिक्षक के बोलने के लिए हिंदी पाठ लिखें…"
	voice_input.text = "नमस्ते! आज हम नया पाठ पढ़ेंगे।"
	voice_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(voice_input)
	voice_button = Button.new()
	voice_button.text = "शिक्षक से बुलवाएँ"
	voice_button.disabled = not teacher_voice.is_ready()
	voice_button.pressed.connect(_speak_classroom_text)
	controls.add_child(voice_button)
	var stop_button := Button.new()
	stop_button.text = "रोकें"
	stop_button.pressed.connect(_stop_classroom_speech)
	controls.add_child(stop_button)
	voice_status = Label.new()
	voice_status.text = _classroom_voice_initial_status()
	layout.add_child(voice_status)



func _build_pdf_page_controls() -> void:
	var layer := CanvasLayer.new()
	layer.name = "ImportedPDFPageControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.30
	panel.anchor_top = 0.82
	panel.anchor_right = 0.70
	panel.anchor_bottom = 0.91
	layer.add_child(panel)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(row)
	var previous := Button.new()
	previous.text = "◀ पिछले 4"
	previous.pressed.connect(_show_previous_pdf_page)
	row.add_child(previous)
	pdf_page_status = Label.new()
	pdf_page_status.text = "PDF pages library खाली है"
	pdf_page_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pdf_page_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(pdf_page_status)
	var next := Button.new()
	next.text = "अगले 4 ▶"
	next.pressed.connect(_show_next_pdf_page)
	row.add_child(next)
	_load_imported_pdf_pages()

func _load_imported_pdf_pages() -> void:
	var manifest_path := "user://imported_pdf_pages.json"
	imported_pdf_pages.clear()
	if FileAccess.file_exists(manifest_path):
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		if typeof(parsed) == TYPE_ARRAY:
			imported_pdf_pages = parsed
	if imported_pdf_pages.is_empty():
		if pdf_page_status:
			pdf_page_status.text = "PDF pages library खाली है"
		return
	imported_page_index = clampi(imported_page_index, 0, imported_pdf_pages.size() - 1)
	_show_imported_pdf_page(imported_page_index)

func _show_previous_pdf_page() -> void:
	if imported_pdf_pages.is_empty():
		_load_imported_pdf_pages()
		return
	if imported_page_index == 0:
		imported_page_index = int((imported_pdf_pages.size() - 1) / 4) * 4
	else:
		imported_page_index = maxi(0, imported_page_index - 4)
	_show_imported_pdf_page(imported_page_index)

func _show_next_pdf_page() -> void:
	if imported_pdf_pages.is_empty():
		_load_imported_pdf_pages()
		return
	if imported_page_index + 4 >= imported_pdf_pages.size():
		imported_page_index = 0
	else:
		imported_page_index += 4
	_show_imported_pdf_page(imported_page_index)

func _show_imported_pdf_page(index: int) -> void:
	if index < 0 or index >= imported_pdf_pages.size() or lesson_player == null:
		return
	var board_items: Array = []
	var last_index := mini(index + 4, imported_pdf_pages.size())
	for page_index in range(index, last_index):
		var page = imported_pdf_pages[page_index]
		if typeof(page) != TYPE_DICTIONARY:
			continue
		var image_width := maxf(1.0, float(page.get("width", 1)))
		var image_height := maxf(1.0, float(page.get("height", 1)))
		var image_aspect := image_width / image_height
		var local_index := page_index - index
		var column := local_index % 2
		var row_index := int(local_index / 2)
		var cell_x := 0.025 + float(column) * 0.49
		var cell_y := 0.06 + float(row_index) * 0.46
		var cell_width := 0.45
		var cell_height := 0.40
		var height := cell_height
		var width := minf(cell_width, height * 3.62 * image_aspect / 6.72)
		var item := {
			"path": str(page.get("path", "")),
			"page_number": int(page.get("page_number", page_index + 1)),
			"x": cell_x + (cell_width - width) * 0.5,
			"y": cell_y,
			"width": width,
			"height": height
		}
		board_items.append(item)
	lesson_player._apply_board_media(board_items)
	if pdf_page_status:
		pdf_page_status.text = "पृष्ठ %d–%d / %d" % [index + 1, last_index, imported_pdf_pages.size()]

func _build_offline_ai_controls() -> void:
	offline_store = TeacherStudyStore.new(TeacherStudyStore.OFFLINE)
	offline_store.load_store()
	offline_ai = AndroidOfflineTeacherAI.new()
	offline_ai.token_received.connect(_on_offline_ai_token)
	offline_ai.generation_completed.connect(_on_offline_ai_completed)
	offline_ai.ai_error.connect(_on_offline_ai_error)
	var config := ConfigFile.new()
	var saved_path := ""
	if config.load("user://offline_teacher_model.cfg") == OK:
		saved_path = str(config.get_value("offline_teacher", "model_path", ""))
	var layer := CanvasLayer.new()
	layer.name = "OfflineAIClassroomControls"
	add_child(layer)
	var panel := PanelContainer.new()
	panel.anchor_left = 0.04
	panel.anchor_top = 0.18
	panel.anchor_right = 0.96
	panel.anchor_bottom = 0.32
	layer.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 3)
	panel.add_child(layout)
	var row := HBoxContainer.new()
	layout.add_child(row)
	ai_question = LineEdit.new()
	ai_question.placeholder_text = "Offline Notes से सवाल पूछें…"
	ai_question.text = "मेरे Notes के आधार पर यह अध्याय शुरुआत से पढ़ाओ।"
	ai_question.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(ai_question)
	ai_ask_button = Button.new()
	ai_ask_button.text = "पढ़ाना शुरू"
	ai_ask_button.disabled = true
	ai_ask_button.pressed.connect(_ask_classroom_ai)
	row.add_child(ai_ask_button)
	ai_status = Label.new()
	ai_status.text = "Offline AI bridge जाँची जा रही है…"
	layout.add_child(ai_status)
	if not offline_ai.is_available():
		_set_offline_ai_status("इस Android build में Offline AI plugin उपलब्ध नहीं है।")
	elif saved_path.is_empty():
		_set_offline_ai_status("पहले Teacher Hub में compatible .litertlm मॉडल चुनें।")
	else:
		_set_offline_ai_status("लोकल मॉडल लोड हो रहा है…")
		offline_ai.ready_changed.connect(_on_classroom_ai_ready)
		offline_ai.load_model(saved_path)

func _ask_classroom_ai() -> void:
	if offline_store == null or offline_ai == null:
		return
	var built := OfflineTeacherPrompt.build(ai_question.text, offline_store.get_notes())
	if not bool(built.get("ok", false)):
		_set_offline_ai_status("पहले Offline Teacher में Notes सेव करें और सवाल लिखें।")
		return
	ai_response = ""
	ai_ask_button.disabled = true
	_set_offline_ai_status("Offline AI पाठ तैयार कर रहा है…")
	if not offline_ai.ask(str(built.prompt)):
		ai_ask_button.disabled = false
		_set_offline_ai_status("AI request शुरू नहीं हो सकी।")

func _on_offline_ai_token(chunk: String) -> void:
	ai_response += chunk
	_set_status(ai_response)
	if board_text:
		board_text.text = ai_response.left(420)

func _on_offline_ai_completed() -> void:
	if ai_response.strip_edges().is_empty():
		_on_offline_ai_error("AI ने खाली जवाब दिया।")
		return
	if teacher_voice == null or not teacher_voice.is_ready():
		_set_offline_ai_status("जवाब तैयार है, लेकिन Hindi TTS उपलब्ध नहीं है।")
		if ai_ask_button:
			ai_ask_button.disabled = false
		return
	ai_segments = AILessonSegmenter.split_into_segments(ai_response, 220)
	ai_segment_index = 0
	if ai_segments.is_empty():
		_on_offline_ai_error("जवाब को पढ़ाने के हिस्सों में नहीं बाँटा जा सका।")
		return
	ai_segment_mode = true
	_speak_next_ai_segment()

func _speak_next_ai_segment() -> void:
	if ai_segment_index >= ai_segments.size():
		ai_segment_mode = false
		if teacher_actions:
			teacher_actions.play_idle()
		_set_offline_ai_status("पाठ पूरा हुआ। कुल %d हिस्से पढ़ाए गए।" % ai_segments.size())
		if ai_ask_button:
			ai_ask_button.disabled = false
		return
	spoken_text = ai_segments[ai_segment_index]
	if board_text:
		board_text.text = spoken_text
	_set_status(spoken_text)
	if teacher_actions:
		if spoken_text.to_lower().contains("उदाहरण"):
			teacher_actions.set_expression("happy")
			teacher_actions.set_gaze("board")
			teacher_actions.play_gesture("point_board")
		elif spoken_text.to_lower().contains("सार") or spoken_text.to_lower().contains("निष्कर्ष"):
			teacher_actions.set_expression("focused")
			teacher_actions.set_gaze("camera")
			teacher_actions.play_gesture("emphasis")
		else:
			teacher_actions.set_expression("encouraging")
			teacher_actions.set_gaze("camera")
			teacher_actions.play_talk()
	_set_offline_ai_status("पाठ का हिस्सा %d/%d पढ़ाया जा रहा है।" % [ai_segment_index + 1, ai_segments.size()])
	if not teacher_voice.speak(spoken_text):
		ai_segment_mode = false
		_set_offline_ai_status("हिस्सा %d पर Hindi TTS शुरू नहीं हुई।" % (ai_segment_index + 1))
		if ai_ask_button:
			ai_ask_button.disabled = false

func _on_classroom_ai_ready(is_ready: bool) -> void:
	if ai_ask_button:
		ai_ask_button.disabled = not is_ready
	_set_offline_ai_status("Offline AI तैयार है।" if is_ready else "Offline AI मॉडल लोड नहीं हो पाया।")

func _on_offline_ai_error(message: String) -> void:
	_set_offline_ai_status("Offline AI: " + message)
	if ai_ask_button:
		ai_ask_button.disabled = false

func _set_offline_ai_status(message: String) -> void:
	if ai_status:
		ai_status.text = message

func _classroom_voice_initial_status() -> String:
	if not teacher_voice.is_available():
		return "इस Android build में Hindi TTS bridge उपलब्ध नहीं है।"
	return "Hindi TTS तैयार है।" if teacher_voice.is_ready() else "Hindi TTS engine/voice तैयार होने की प्रतीक्षा…"

func _speak_classroom_text() -> void:
	if teacher_voice == null or voice_input == null or not teacher_voice.speak(voice_input.text):
		_set_classroom_voice_status("Hindi TTS तैयार नहीं है या पाठ खाली है। Android TTS settings जाँचें।")
	else:
		spoken_text = voice_input.text
		if lip_sync:
			lip_sync.set_viseme("sil", 0.0)
		_set_classroom_voice_status("शिक्षक की आवाज़ शुरू हो रही है…")

func _stop_classroom_speech() -> void:
	ai_segment_mode = false
	ai_segments.clear()
	if teacher_voice:
		teacher_voice.stop()
	if lip_sync:
		lip_sync.stop()
	if teacher_actions:
		teacher_actions.play_idle()
	_set_classroom_voice_status("आवाज़ रोक दी गई।")

func _on_classroom_speech_started() -> void:
	if teacher_actions and not ai_segment_mode:
		teacher_actions.play_talk()
	_set_classroom_voice_status("शिक्षक बोल रहे हैं।")

func _on_classroom_speech_completed() -> void:
	if ai_segment_mode:
		ai_segment_index += 1
		_speak_next_ai_segment()
		return
	if lip_sync:
		lip_sync.stop()
	if teacher_actions:
		teacher_actions.play_idle()
	_set_classroom_voice_status("बोलना पूरा हुआ।")

func _on_classroom_speech_error(message: String) -> void:
	ai_segment_mode = false
	if ai_ask_button:
		ai_ask_button.disabled = false
	if lip_sync:
		lip_sync.stop()
	if teacher_actions:
		teacher_actions.play_idle()
	_set_classroom_voice_status(message)

func _on_classroom_voice_ready(is_ready: bool) -> void:
	if voice_button:
		voice_button.disabled = not is_ready
	_set_classroom_voice_status("Hindi TTS तैयार है।" if is_ready else "Hindi TTS voice उपलब्ध नहीं है। Android TTS settings जाँचें।")

func _set_classroom_voice_status(message: String) -> void:
	if voice_status:
		voice_status.text = message

func _exit_tree() -> void:
	if teacher_voice:
		teacher_voice.stop()


func _on_classroom_speech_range_started(start_index: int, end_index: int) -> void:
	if lip_sync == null or spoken_text.is_empty():
		return
	var safe_start := clampi(start_index, 0, spoken_text.length())
	var safe_end := clampi(end_index, safe_start, spoken_text.length())
	var piece := spoken_text.substr(safe_start, safe_end - safe_start)
	lip_sync.set_viseme(_hindi_piece_to_viseme(piece), 0.82)

func _hindi_piece_to_viseme(piece: String) -> String:
	if piece.strip_edges().is_empty():
		return "sil"
	for character in piece:
		if character in ["प", "ब", "म"]:
			return "PP"
		if character in ["फ", "व"]:
			return "FF"
		if character in ["क", "ख", "ग", "घ"]:
			return "kk"
		if character in ["च", "छ", "ज", "झ"]:
			return "CH"
		if character in ["श", "ष", "स", "ह"]:
			return "SS"
		if character == "र":
			return "RR"
		if character in ["त", "थ", "द", "ध", "ट", "ठ", "ड", "ढ"]:
			return "DD"
		if character in ["न", "ण", "ल"]:
			return "nn"
		if character in ["आ", "ा", "अ"]:
			return "aa"
		if character in ["इ", "ई", "ि", "ी", "ए", "े", "ऐ", "ै"]:
			return "I"
		if character in ["उ", "ऊ", "ु", "ू"]:
			return "U"
		if character in ["ओ", "ो", "औ", "ौ"]:
			return "O"
	return "aa"
