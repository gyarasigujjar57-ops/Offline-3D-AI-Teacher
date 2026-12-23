class_name AndroidOfflineTeacherAI
extends RefCounted

signal picker_started
signal model_selected(path: String, display_name: String, size_bytes: int)
signal picker_failed(message: String)
signal ready_changed(is_ready: bool)
signal token_received(text: String)
signal generation_completed
signal ai_error(message: String)

const PLUGIN_NAME := "DocumentImporter"
var _plugin: Object

func _init() -> void:
	if Engine.has_singleton(PLUGIN_NAME):
		_plugin = Engine.get_singleton(PLUGIN_NAME)
		_plugin.offline_model_picker_started.connect(func() -> void: picker_started.emit())
		_plugin.offline_model_selected.connect(_on_model_selected)
		_plugin.offline_model_picker_failed.connect(func(message: String) -> void: picker_failed.emit(message))
		_plugin.offline_ai_ready.connect(func(value: bool) -> void: ready_changed.emit(value))
		_plugin.offline_ai_token.connect(func(value: String) -> void: token_received.emit(value))
		_plugin.offline_ai_completed.connect(func() -> void: generation_completed.emit())
		_plugin.offline_ai_error.connect(func(message: String) -> void: ai_error.emit(message))

func is_available() -> bool:
	return _plugin != null

func open_model_picker() -> bool:
	if _plugin == null:
		return false
	_plugin.openOfflineModelPicker()
	return true

func load_model(path: String) -> bool:
	if _plugin == null or path.strip_edges().is_empty():
		return false
	_plugin.loadOfflineTeacherModel(path)
	return true

func ask(prompt: String) -> bool:
	if _plugin == null or prompt.strip_edges().is_empty():
		return false
	_plugin.askOfflineTeacher(prompt)
	return true

func close_model() -> void:
	if _plugin != null:
		_plugin.closeOfflineTeacherModel()

func _on_model_selected(path: String, display_name: String, size_bytes: int) -> void:
	model_selected.emit(path, display_name, size_bytes)
