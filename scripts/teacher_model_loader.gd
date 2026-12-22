extends Node
class_name TeacherModelLoader

const MODEL_PATH := "res://assets/characters/teacher.glb"

var loaded_model: Node3D
var animation_player: AnimationPlayer
var skeleton: Skeleton3D

func load_model(fallback: Node3D) -> Node3D:
	if not ResourceLoader.exists(MODEL_PATH):
		push_warning("Teacher GLB not found at " + MODEL_PATH + "; keeping geometric fallback.")
		return null

	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_error("Teacher GLB could not be imported as a PackedScene.")
		return null

	var instance := packed.instantiate()
	if not instance is Node3D:
		push_error("Teacher GLB root is not a Node3D.")
		instance.queue_free()
		return null

	loaded_model = instance as Node3D
	loaded_model.name = "TeacherCharacter"
	var parent := fallback.get_parent()
	parent.add_child(loaded_model)
	loaded_model.transform = fallback.transform
	fallback.visible = false

	var skeleton_nodes := loaded_model.find_children("*", "Skeleton3D", true, false)
	if not skeleton_nodes.is_empty():
		skeleton = skeleton_nodes[0] as Skeleton3D
		print("Teacher GLB loaded: %d skeleton bones." % skeleton.get_bone_count())
	else:
		push_warning("Teacher GLB imported, but no Skeleton3D was found.")

	var players := loaded_model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		animation_player = players[0] as AnimationPlayer
		print("Teacher GLB animation clips: %d" % animation_player.get_animation_list().size())
		if animation_player.has_animation("Idle"):
			animation_player.play("Idle")
	else:
		push_warning("Teacher GLB imported, but no AnimationPlayer was found.")

	return loaded_model

func play_animation(animation_name: String) -> bool:
	if animation_player == null or not animation_player.has_animation(animation_name):
		return false
	animation_player.play(animation_name)
	return true
