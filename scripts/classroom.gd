extends Node3D

# First playable foundation: a fixed teaching studio, board and a simple
# assembled teacher silhouette. No capsule primitive is used.
var board_text: Label3D\nvar board_writer: BoardWriter\nvar teacher_actions: TeacherActions

func _ready() -> void:
	_build_lighting()
	_build_room()
	_build_board()
	_build_teacher()
	_build_ui_hint()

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

func _cylinder(parent: Node3D, top: float, bottom: float, height: float, pos: Vector3, color: Color, node_name: String) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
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
	camera.position = Vector3(0, 3.1, 10.5)
	camera.rotation_degrees = Vector3(-8, 0, 0)
	camera.current = true
	add_child(camera)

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
	board_text.rotation = Vector3(0, 0, 0)
	add_child(board_text)

func _build_teacher() -> void:
	var teacher := Node3D.new()
	teacher.name = "TeacherPlaceholder"
	teacher.position = Vector3(-4.1, 0, -2.4)
	add_child(teacher)
	var suit := _material(Color(0.10, 0.16, 0.25))
	var skin := _material(Color(0.66, 0.43, 0.30))
	var shirt := _material(Color(0.82, 0.85, 0.88))
	_box(teacher, Vector3(0.82, 1.25, 0.42), Vector3(0, 1.55, 0), Color(0.10, 0.16, 0.25), "Torso")
	_sphere(teacher, 0.34, Vector3(0, 2.48, 0), Color(0.66, 0.43, 0.30), "Head")
	_box(teacher, Vector3(0.12, 0.52, 0.08), Vector3(0, 1.62, -0.225), Color(0.82, 0.85, 0.88), "ShirtFront")
	_box(teacher, Vector3(0.22, 0.9, 0.24), Vector3(-0.54, 1.62, 0), Color(0.10, 0.16, 0.25), "LeftArm")
	_box(teacher, Vector3(0.22, 0.9, 0.24), Vector3(0.54, 1.62, 0), Color(0.10, 0.16, 0.25), "RightArm")
	_sphere(teacher, 0.14, Vector3(-0.54, 1.12, 0), Color(0.66, 0.43, 0.30), "LeftHand")
	_sphere(teacher, 0.14, Vector3(0.54, 1.12, 0), Color(0.66, 0.43, 0.30), "RightHand")
	_box(teacher, Vector3(0.31, 1.05, 0.34), Vector3(-0.22, 0.53, 0), Color(0.07, 0.09, 0.13), "LeftLeg")
	_box(teacher, Vector3(0.31, 1.05, 0.34), Vector3(0.22, 0.53, 0), Color(0.07, 0.09, 0.13), "RightLeg")
	_box(teacher, Vector3(0.38, 0.16, 0.55), Vector3(-0.22, 0.08, 0.05), Color(0.025, 0.03, 0.04), "LeftShoe")
	_box(teacher, Vector3(0.38, 0.16, 0.55), Vector3(0.22, 0.08, 0.05), Color(0.025, 0.03, 0.04), "RightShoe")

func _build_ui_hint() -> void:
	var hint := Label3D.new()
	hint.name = "PrototypeStatus"
	hint.text = "STUDIO PROTOTYPE  •  TEACHER MODEL PLACEHOLDER"
	hint.font_size = 28
	hint.pixel_size = 0.004
	hint.modulate = Color(0.72, 0.82, 0.95)
	hint.position = Vector3(-4.4, 0.5, -4.35)
	add_child(hint)

func _setup_demo_controls() -> void:
	var help := Label3D.new()
	help.name = "DemoControlsHint"
	help.text = "DEMO: SPACE = WRITE  |  C = CLEAR  |  1 = CAMERA  |  2 = BOARD  |  3 = POINT"
	help.font_size = 22
	help.pixel_size = 0.004
	help.modulate = Color(0.85, 0.9, 1.0)
	help.position = Vector3(-4.5, 0.18, -4.25)
	add_child(help)

func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_SPACE:
			if board_writer:
				board_writer.play_demo_lesson()
			if teacher_actions:
				teacher_actions.look_at_board()
		KEY_C:
			if board_writer:
				board_writer.clear_board()
		KEY_1:
			if teacher_actions:
				teacher_actions.face_camera()
		KEY_2:
			if teacher_actions:
				teacher_actions.look_at_board()
		KEY_3:
			if teacher_actions:
				teacher_actions.point_to_board()
