extends Node
class_name LessonPlayer

signal lesson_started
signal lesson_finished
signal lesson_status(message: String)

var board_label: Label3D
var board_writer: BoardWriter
var teacher_actions: TeacherActions
var lip_sync: TeacherLipSync
var audio_player: AudioStreamPlayer
var media_image: TextureRect
var media_video: VideoStreamPlayer
var media_annotations: LessonAnnotationOverlay
var media_page_label: Label
var board_side_label: Label
var board_side_surface: ColorRect
var board_media_root: Node3D
var events: Array[Dictionary] = []
var viseme_events: Array = []
var next_event := 0
var elapsed := 0.0
var playing := false
var audio_mode := false
var gesture_until := -1.0
var gesture_active := false

func _ready() -> void:
	audio_player = AudioStreamPlayer.new()
	audio_player.name = "LessonAudio"
	add_child(audio_player)
	var model_root := get_tree().current_scene.find_child("TeacherCharacter", true, false) as Node3D
	if model_root:
		lip_sync = TeacherLipSync.new()
		lip_sync.name = "TeacherLipSync"
		add_child(lip_sync)
		if not lip_sync.setup(model_root, audio_player):
			lip_sync.queue_free()
			lip_sync = null
			push_warning("TeacherLipSync could not bind to the teacher's verified viseme morph targets.")

func set_voice_stream(stream: AudioStream) -> void:
	if audio_player == null:
		push_warning("LessonPlayer: audio player is not ready.")
		return
	audio_player.stream = stream

func load_lesson_file(path: String) -> bool:
	if audio_player:
		audio_player.stop()
		audio_player.stream = null
	viseme_events.clear()
	if not FileAccess.file_exists(path):
		lesson_status.emit("Lesson file nahi mili: " + path)
		return false
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(parsed) != TYPE_DICTIONARY or not parsed.has("events") or typeof(parsed.events) != TYPE_ARRAY:
		lesson_status.emit("Lesson JSON format galat hai.")
		return false
	var timeline_check := LessonTimelineValidator.validate_event_order(parsed.events)
	if not bool(timeline_check.get("ok", false)):
		lesson_status.emit(str(timeline_check.get("error", "Lesson timeline invalid hai.")))
		return false
	if parsed.has("audio") and typeof(parsed.audio) == TYPE_STRING and not str(parsed.audio).strip_edges().is_empty():
		var audio_path := str(parsed.audio)
		if ResourceLoader.exists(audio_path):
			var loaded_audio := load(audio_path)
			if loaded_audio is AudioStream:
				set_voice_stream(loaded_audio as AudioStream)
			else:
				lesson_status.emit("Lesson audio file AudioStream nahi hai.")
				return false
		else:
			lesson_status.emit("Lesson audio nahi mili: " + audio_path)
			return false
	var raw_visemes = parsed.get("visemes", [])
	if typeof(raw_visemes) != TYPE_ARRAY:
		lesson_status.emit("Lesson visemes array format mein hone chahiye.")
		return false
	var validated_events: Array[Dictionary] = []
	var allowed_actions := ["camera", "neutral", "board", "point", "talk", "wave", "think", "write", "walk", "clear"]
	for index in range(parsed.events.size()):
		var item = parsed.events[index]
		if typeof(item) != TYPE_DICTIONARY:
			lesson_status.emit("Lesson event %d object nahi hai." % (index + 1))
			return false
		if not item.has("time") or not item.has("text"):
			lesson_status.emit("Lesson event %d mein time ya text missing hai." % (index + 1))
			return false
		var event_time = item.time
		if typeof(event_time) != TYPE_INT and typeof(event_time) != TYPE_FLOAT:
			lesson_status.emit("Lesson event %d ka time number hona chahiye." % (index + 1))
			return false
		if not is_finite(float(event_time)) or float(event_time) < 0.0:
			lesson_status.emit("Lesson event %d ka time valid non-negative number hona chahiye." % (index + 1))
			return false
		if typeof(item.text) != TYPE_STRING or item.text.strip_edges().is_empty():
			lesson_status.emit("Lesson event %d ka text khaali ya invalid hai." % (index + 1))
			return false
		var media_check := LessonMediaValidator.validate_event(item)
		if not bool(media_check.get("ok", false)):
			lesson_status.emit("Lesson event %d: %s" % [index + 1, str(media_check.get("error", "Media instruction invalid hai."))])
			return false
		var action := str(item.get("action", "camera"))
		if not allowed_actions.has(action):
			lesson_status.emit("Lesson event %d ka action supported nahi hai: %s" % [index + 1, action])
			return false
		var gesture := str(item.get("gesture", "")).to_lower()
		var allowed_gestures := ["", "none", "idle", "open_palm", "emphasis", "point_board", "wave", "write", "think", "talk"]
		if not allowed_gestures.has(gesture):
			lesson_status.emit("Lesson event %d ka gesture supported nahi hai: %s" % [index + 1, gesture])
			return false
		if item.has("gesture_duration"):
			var gesture_duration = item.gesture_duration
			if (typeof(gesture_duration) != TYPE_INT and typeof(gesture_duration) != TYPE_FLOAT) or not is_finite(float(gesture_duration)) or float(gesture_duration) <= 0.0:
				lesson_status.emit("Lesson event %d ka gesture_duration positive number hona chahiye." % (index + 1))
				return false
		var gaze := str(item.get("gaze", "")).to_lower()
		if not gaze.is_empty() and not TeacherActions.GAZE_DIRECTIONS.has(gaze):
			lesson_status.emit("Lesson event %d ka gaze supported nahi hai: %s" % [index + 1, gaze])
			return false
		var expression := str(item.get("expression", item.get("emotion", ""))).to_lower()
		if not expression.is_empty() and not TeacherFaceController.EXPRESSION_PRESETS.has(expression):
			lesson_status.emit("Lesson event %d ka expression supported nahi hai: %s" % [index + 1, expression])
			return false
		validated_events.append(item)
	if not raw_visemes.is_empty() and (not parsed.has("audio") or typeof(parsed.audio) != TYPE_STRING or str(parsed.audio).strip_edges().is_empty()):
		lesson_status.emit("Viseme timeline ke liye valid lesson audio file bhi deni hogi.")
		return false
	# Preserve the exact authored order. Never silently reorder teacher directions.
	events = validated_events
	viseme_events = raw_visemes.duplicate(true)
	lesson_status.emit("Lesson load hui: %d steps, %d viseme events" % [events.size(), viseme_events.size()])
	return not events.is_empty()

func play() -> void:
	if events.is_empty():
		lesson_status.emit("Pehle valid lesson load karo.")
		return
	stop()
	elapsed = 0.0
	next_event = 0
	gesture_active = false
	gesture_until = -1.0
	playing = true
	audio_mode = audio_player.stream != null
	if audio_mode:
		audio_player.play()
		if lip_sync and not viseme_events.is_empty():
			if not lip_sync.start_viseme_timeline(viseme_events, true):
				lesson_status.emit("Viseme timing invalid hai; audio chalega, lip sync amplitude fallback par rahega.")
		if teacher_actions:
			teacher_actions.play_talk()
	lesson_started.emit()
	lesson_status.emit("Lesson chal rahi hai.")

func pause() -> void:
	if not playing:
		return
	playing = false
	if audio_mode:
		audio_player.stream_paused = true
	if media_video and media_video.visible:
		media_video.paused = true
	lesson_status.emit("Lesson pause hai.")

func resume() -> void:
	if playing or events.is_empty():
		return
	playing = true
	if audio_mode:
		audio_player.stream_paused = false
	if media_video and media_video.visible:
		media_video.paused = false
	lesson_status.emit("Lesson dobara shuru.")

func stop() -> void:
	playing = false
	if audio_player:
		audio_player.stop()
	_hide_media()
	gesture_active = false
	gesture_until = -1.0
	audio_mode = false
	if lip_sync:
		lip_sync.stop()
	if teacher_actions:
		teacher_actions.play_idle()

func _process(delta: float) -> void:
	if not playing:
		return
	if audio_mode:
		elapsed = audio_player.get_playback_position()
		if lip_sync:
			lip_sync.set_timeline_time(elapsed)
	else:
		elapsed += delta
	while next_event < events.size() and float(events[next_event].time) <= elapsed:
		_apply_event(events[next_event])
		next_event += 1
	if gesture_active and elapsed >= gesture_until:
		gesture_active = false
		gesture_until = -1.0
		if teacher_actions:
			teacher_actions.play_talk()
	if next_event >= events.size():
		if not audio_mode or not audio_player.playing:
			playing = false
			if lip_sync:
				lip_sync.stop()
			if teacher_actions:
				teacher_actions.play_idle()
			lesson_finished.emit()
			lesson_status.emit("Lesson complete.")

func _apply_event(event: Dictionary) -> void:
	if event.has("board_media"):
		_apply_board_media(event.board_media)
	if event.has("media_type"):
		_apply_media_event(event)
	if teacher_actions:
		var expression := str(event.get("expression", event.get("emotion", ""))).to_lower()
		if not expression.is_empty():
			teacher_actions.set_expression(expression)
	if board_label and event.has("board_text"):
		board_label.text = str(event.board_text)
	if teacher_actions and event.has("gaze"):
		teacher_actions.set_gaze(str(event.gaze))

	# Board operations are independent from the teacher's body gesture.
	# This lets a scripted "write" gesture animate the arm and draw on the board.
	var action := str(event.get("action", "camera"))
	if action == "write" and board_writer:
		board_writer.play_demo_lesson()
	elif action == "clear" and board_writer:
		board_writer.clear_board()

	var gesture := str(event.get("gesture", "")).to_lower()
	if teacher_actions and not gesture.is_empty():
		if teacher_actions.play_gesture(gesture):
			var duration := float(event.get("gesture_duration", 1.5))
			gesture_until = elapsed + duration
			gesture_active = true
	elif teacher_actions:
		match action:
			"board":
				teacher_actions.look_at_board()
			"point":
				teacher_actions.point_to_board()
			"talk":
				teacher_actions.play_talk()
			"wave":
				teacher_actions.play_wave()
			"think":
				teacher_actions.play_think()
			"write":
				teacher_actions.look_at_board()
				teacher_actions.play_write()
			"walk":
				teacher_actions.play_walk()
			"camera":
				teacher_actions.face_camera()
			"neutral":
				teacher_actions.return_to_neutral()
	lesson_status.emit("Step %d: %s" % [next_event + 1, str(event.text)])


func _apply_board_media(items: Array) -> void:
	if board_media_root == null:
		lesson_status.emit("3D board photo layer available nahi hai.")
		return
	for child in board_media_root.get_children():
		child.queue_free()
	var board_width := 6.72
	var board_height := 3.62
	for index in range(items.size()):
		var item: Dictionary = items[index]
		var texture: Texture2D = _load_board_texture(str(item.path))
		if texture == null:
			lesson_status.emit("Board photo load nahi hui: " + str(item.path))
			continue
		var x := float(item.x)
		var y := float(item.y)
		var width := float(item.width)
		var height := float(item.height)
		var photo := MeshInstance3D.new()
		photo.name = "BoardPhoto_%d_Page_%d" % [index + 1, int(item.page_number)]
		var quad := QuadMesh.new()
		quad.size = Vector2(width * board_width, height * board_height)
		photo.mesh = quad
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_texture = texture
		photo.material_override = material
		photo.position = Vector3(
			-board_width * 0.5 + (x + width * 0.5) * board_width,
			board_height * 0.5 - (y + height * 0.5) * board_height,
			0.025 + float(index) * 0.002
		)
		photo.rotation_degrees.z = float(item.get("rotation", 0.0))
		board_media_root.add_child(photo)
		var page_label := Label3D.new()
		page_label.name = "PageNumber_%d" % int(item.page_number)
		page_label.text = "पृष्ठ %d" % int(item.page_number)
		page_label.font_size = 24
		page_label.pixel_size = 0.004
		page_label.modulate = Color(0.04, 0.07, 0.10)
		page_label.position = Vector3(photo.position.x, photo.position.y + height * board_height * 0.5 + 0.07, photo.position.z + 0.003)
		board_media_root.add_child(page_label)
	lesson_status.emit("Smart Board par %d photo placement(s) dikhaye gaye." % items.size())

func _apply_media_event(event: Dictionary) -> void:
	var media_type := str(event.get("media_type", "hide")).to_lower()
	if media_type == "hide":
		_hide_media()
		return
	if board_side_label:
		board_side_label.text = str(event.get("board_text", ""))
		board_side_label.visible = not board_side_label.text.is_empty()
	if board_side_surface:
		board_side_surface.visible = board_side_label != null and not board_side_label.text.is_empty()
	if media_page_label:
		var page_number := int(event.get("page_number", 0))
		media_page_label.text = ("पृष्ठ %d" % page_number) if page_number > 0 else str(event.get("media_caption", ""))
		media_page_label.visible = page_number > 0 or not str(event.get("media_caption", "")).is_empty()
	var media_path := str(event.get("media_path", ""))
	if media_type == "image":
		if media_video:
			media_video.stop()
			media_video.visible = false
		if media_image:
			var resource = load(media_path)
			if resource is Texture2D:
				media_image.texture = resource as Texture2D
				media_image.visible = true
				if media_annotations:
					media_annotations.visible = true
					media_annotations.set_annotations(event.get("annotations", []))
				lesson_status.emit("Script ke mutabik photo dikhayi ja rahi hai.")
			else:
				lesson_status.emit("Photo load nahi hui: " + media_path)
	elif media_type == "video":
		if media_image:
			media_image.visible = false
			media_image.texture = null
		if media_annotations:
			media_annotations.clear_annotations()
			media_annotations.visible = false
		if media_video:
			var resource = load(media_path)
			if resource is VideoStream:
				media_video.stop()
				media_video.stream = resource as VideoStream
				media_video.visible = true
				media_video.play()
				lesson_status.emit("Script ke mutabik video chal raha hai.")
			else:
				lesson_status.emit("Video load nahi hua: " + media_path)

func _hide_media() -> void:
	if board_media_root:
		for child in board_media_root.get_children():
			child.queue_free()
	if media_image:
		media_image.visible = false
		media_image.texture = null
	if media_annotations:
		media_annotations.clear_annotations()
		media_annotations.visible = false
	if media_video:
		media_video.stop()
		media_video.visible = false
	if media_page_label:
		media_page_label.visible = false
	if board_side_label:
		board_side_label.visible = false
	if board_side_surface:
		board_side_surface.visible = false

func _load_board_texture(path: String) -> Texture2D:
	if path.begins_with("res://"):
		return load(path) as Texture2D
	if path.begins_with("user://") and FileAccess.file_exists(path):
		var image := Image.new()
		if image.load(path) == OK:
			return ImageTexture.create_from_image(image)
	return null
