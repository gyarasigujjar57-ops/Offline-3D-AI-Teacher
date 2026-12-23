extends Node3D
class_name BoardWriter

# Authored stroke paths are revealed segment-by-segment. Coordinates are
# local to the board: x = horizontal, y = vertical, z = slightly in front.
@export var seconds_per_segment: float = 0.16
var _vertices: Array[Vector3] = []
var _mesh_instance: MeshInstance3D
var _line_mesh: ImmediateMesh
var _line_material: StandardMaterial3D
var _generation := 0

func _ready() -> void:
	_line_mesh = ImmediateMesh.new()
	_line_material = StandardMaterial3D.new()
	_line_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_line_material.albedo_color = Color(0.08, 0.20, 0.32)
	_line_material.no_depth_test = true
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "HandwritingStrokes"
	_mesh_instance.mesh = _line_mesh
	add_child(_mesh_instance)

func clear_board() -> void:
	_generation += 1
	_vertices.clear()
	_rebuild_mesh()

func draw_polyline(points: Array[Vector3], reveal: bool = false) -> void:
	if points.size() < 2:
		return
	_generation += 1
	var my_generation := _generation
	if not reveal:
		for index in range(1, points.size()):
			_vertices.append(points[index - 1])
			_vertices.append(points[index])
		_rebuild_mesh()
		return
	for index in range(1, points.size()):
		if my_generation != _generation:
			return
		_vertices.append(points[index - 1])
		_vertices.append(points[index])
		_rebuild_mesh()
		await get_tree().create_timer(maxf(seconds_per_segment, 0.01)).timeout

func play_demo_lesson() -> void:
	clear_board()
	var my_generation := _generation
	var strokes: Array = [
		[Vector3(-2.65, 1.25, 0.08), Vector3(2.35, 1.25, 0.08)],
		[Vector3(-1.85, -1.15, 0.08), Vector3(-1.85, 0.55, 0.08)],
		[Vector3(-1.85, -1.15, 0.08), Vector3(2.1, -1.15, 0.08)],
		[Vector3(-1.55, -0.85, 0.08), Vector3(-0.75, -0.45, 0.08), Vector3(0.05, -0.2, 0.08), Vector3(0.9, 0.35, 0.08), Vector3(1.75, 0.75, 0.08)]
	]
	for stroke in strokes:
		for index in range(1, stroke.size()):
			if my_generation != _generation:
				return
			_vertices.append(stroke[index - 1])
			_vertices.append(stroke[index])
			_rebuild_mesh()
			await get_tree().create_timer(maxf(seconds_per_segment, 0.01)).timeout

func _rebuild_mesh() -> void:
	_line_mesh.clear_surfaces()
	if _vertices.is_empty():
		return
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINES, _line_material)
	for point in _vertices:
		_line_mesh.surface_add_vertex(point)
	_line_mesh.surface_end()
