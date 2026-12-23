class_name AndroidTeacherVoice
extends RefCounted

signal ready_changed(is_ready: bool)
signal speech_started
signal speech_range_started(start_index: int, end_index: int)
signal speech_completed
signal speech_error(message: String)

const PLUGIN_NAME := "DocumentImporter"
var _plugin: Object
var _ready := false

func _init() -> void:
	if not Engine.has_singleton(PLUGIN_NAME):
		return
	_plugin = Engine.get_singleton(PLUGIN_NAME)
	_plugin.teacher_tts_ready.connect(_on_ready_changed)
	_plugin.teacher_tts_started.connect(func() -> void: speech_started.emit())
	_plugin.teacher_tts_range.connect(_on_speech_range_started)
	_plugin.teacher_tts_completed.connect(func() -> void: speech_completed.emit())
	_plugin.teacher_tts_error.connect(func(message: String) -> void: speech_error.emit(message))
	_ready = bool(_plugin.isTeacherTtsReady())

func is_available() -> bool:
	return _plugin != null

func is_ready() -> bool:
	return _ready and _plugin != null and bool(_plugin.isTeacherTtsReady())

func speak(text: String) -> bool:
	if not is_ready() or text.strip_edges().is_empty():
		return false
	_plugin.speakTeacherText(text)
	return true

func stop() -> void:
	if _plugin != null:
		_plugin.stopTeacherSpeech()

func set_speech_rate(rate: float) -> void:
	if _plugin != null:
		_plugin.setTeacherSpeechRate(clampf(rate, 0.75, 1.25))

func _on_speech_range_started(start_index: int, end_index: int) -> void:
	speech_range_started.emit(start_index, end_index)

func _on_ready_changed(value: bool) -> void:
	_ready = value
	ready_changed.emit(value)
