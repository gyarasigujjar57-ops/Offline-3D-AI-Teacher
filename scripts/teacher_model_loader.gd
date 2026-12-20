extends Node
class_name TeacherModelLoader

const MODEL_PATH := "res://assets/characters/teacher.glb"

var loaded_model: Node3D
var animation_player: AnimationPlayer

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

	var players := loaded_model.find_children("*", "AnimationPlayer", true, false)
	if not players.is_empty():
		animation_player = players[0] as AnimationPlayer
		if animation_player.has_animation("Idle"):
			animation_player.play("Idle")
		else:
			push_warning("Teacher GLB has no animation named Idle.")
	else:
		push_warning("No AnimationPlayer found inside Teacher GLB.")

	return loaded_model

func play_animation(animation_name: String) -> bool:
	if animation_player == null or not animation_player.has_animation(animation_name):
		return false
	animation_player.play(animation_name)
	return true
