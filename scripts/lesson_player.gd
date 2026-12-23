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
	var previous_event_time := -1.0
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
		if index > 0 and float(event_time) < previous_event_time:
			lesson_status.emit("Lesson event %d ka time pichhle event se pehle hai. Script ka order sahi karo." % (index + 1))
			return false
		previous_event_time = float(event_time)
		if typeof(item.text) != TYPE_STRING or item.text.strip_edges().is_empty():
			lesson_status.emit("Lesson event %d ka text khaali ya invalid hai." % (index + 1))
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
	lesson_status.emit("Lesson pause hai.")

func resume() -> void:
	if playing or events.is_empty():
		return
	playing = true
	if audio_mode:
		audio_player.stream_paused = false
	lesson_status.emit("Lesson dobara shuru.")

func stop() -> void:
	playing = false
	if audio_player:
		audio_player.stop()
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
	if teacher_actions:
		var expression := str(event.get("expression", event.get("emotion", ""))).to_lower()
		if not expression.is_empty():
			teacher_actions.set_expression(expression)
	if board_label:
		board_label.text = str(event.text)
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
