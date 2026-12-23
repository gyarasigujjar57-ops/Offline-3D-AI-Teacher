extends SceneTree

const MODEL_PATH := "res://assets/characters/teacher.glb"
const REQUIRED_CLIPS := [
	"idle",
	"talk",
	"wave",
	"walk",
	"write on the board",
	"point at the board"
]

func _initialize() -> void:
	call_deferred("_run_validation")

func _run_validation() -> void:
	print("VALIDATION_START")
	print("GODOT_ENGINE_VERSION=", Engine.get_version_info())
	if not ResourceLoader.exists(MODEL_PATH):
		push_error("MODEL_MISSING: " + MODEL_PATH)
		quit(1)
		return

	print("MODEL_LOAD_START")
	var packed := load(MODEL_PATH) as PackedScene
	print("MODEL_LOAD_FINISHED")
	if packed == null:
		push_error("MODEL_IMPORT_FAILED: GLB did not load as PackedScene")
		quit(1)
		return

	print("MODEL_INSTANTIATE_START")
	var instance := packed.instantiate()
	print("MODEL_INSTANTIATE_FINISHED")
	if not instance is Node3D:
		push_error("MODEL_ROOT_INVALID: expected Node3D")
		instance.free()
		quit(1)
		return

	var animation_player: AnimationPlayer
	var skeleton: Skeleton3D
	var stack: Array[Node] = [instance]
	while not stack.is_empty():
		var current: Node = stack.pop_back()
		if current is AnimationPlayer and animation_player == null:
			animation_player = current as AnimationPlayer
		if current is Skeleton3D and skeleton == null:
			skeleton = current as Skeleton3D
		for child in current.get_children():
			stack.append(child)

	if animation_player == null:
		push_error("ANIMATION_PLAYER_MISSING")
		instance.free()
		quit(1)
		return
	if skeleton == null:
		push_error("SKELETON_MISSING")
		instance.free()
		quit(1)
		return

	print("SCENE_SCAN_FINISHED")
	var mesh_count := 0
	var null_mesh_count := 0
	var total_surfaces := 0
	var mesh_report: Array[String] = []
	var found_left_blink := false
	var found_right_blink := false
	var morph_names: Array[String] = []
	for node in instance.find_children("*", "MeshInstance3D", true, false):
		var mesh_node := node as MeshInstance3D
		mesh_count += 1
		if mesh_node.mesh == null:
			null_mesh_count += 1
			mesh_report.append("%s | mesh=NULL" % str(instance.get_path_to(mesh_node)))
			continue
		var surface_count := mesh_node.mesh.get_surface_count()
		total_surfaces += surface_count
		mesh_report.append("%s | mesh=%s | surfaces=%d | skin=%s" % [
			str(instance.get_path_to(mesh_node)),
			mesh_node.mesh.get_class(),
			surface_count,
			str(mesh_node.skin != null)
		])
		for shape_index in range(mesh_node.mesh.get_blend_shape_count()):
			var shape_name: String = str(mesh_node.mesh.get_blend_shape_name(shape_index))
			if not morph_names.has(shape_name):
				morph_names.append(shape_name)
			if shape_name == "eyeBlinkLeft":
				found_left_blink = true
			elif shape_name == "eyeBlinkRight":
				found_right_blink = true

	print("MESH_INSTANCE_COUNT=", mesh_count)
	print("NULL_MESH_COUNT=", null_mesh_count)
	print("TOTAL_MESH_SURFACES=", total_surfaces)
	print("MESH_NODE_REPORT=", mesh_report)
	print("MORPH_SCAN_FINISHED")
	var available: Array[String] = []
	for clip in animation_player.get_animation_list():
		available.append(str(clip).to_lower().replace("_", " ").replace("-", " "))

	print("ANIMATION_LIST_SCAN_FINISHED")
	var missing: Array[String] = []
	for required in REQUIRED_CLIPS:
		var wanted: String = str(required).to_lower()
		var found := false
		for clip in available:
			if clip.replace(" ", "") == wanted.replace(" ", ""):
				found = true
				break
		if not found:
			missing.append(required)

	print("MODEL_IMPORT_OK")
	var bone_names: Array[String] = []
	for bone_index in range(skeleton.get_bone_count()):
		bone_names.append(skeleton.get_bone_name(bone_index))
	print("SKELETON_BONES=", skeleton.get_bone_count())
	print("BONE_NAMES=", bone_names)
	print("ANIMATION_CLIPS=", animation_player.get_animation_list().size())
	print("EYE_BLINK_SHAPES=", found_left_blink and found_right_blink)
	print("MORPH_TARGET_NAMES=", morph_names)
	print("AVAILABLE_CLIPS=", animation_player.get_animation_list())

	if skeleton.get_bone_count() < 20:
		push_error("SKELETON_BONE_COUNT_TOO_LOW")
		instance.free()
		quit(1)
		return
	if mesh_count == 0 or total_surfaces == 0:
		push_error("TEACHER_MESH_GEOMETRY_MISSING")
		instance.free()
		quit(1)
		return
	if not found_left_blink or not found_right_blink:
		push_error("EYE_BLINK_BLENDSHAPES_MISSING")
		instance.free()
		quit(1)
		return
	if not missing.is_empty():
		push_error("REQUIRED_ANIMATIONS_MISSING: " + ", ".join(missing))
		instance.free()
		quit(1)
		return

	print("TEACHER_MODEL_VALIDATION_SUCCESS")
	instance.free()
	quit(0)

# CI trigger: report mesh resources and surfaces to diagnose renderer warnings.
