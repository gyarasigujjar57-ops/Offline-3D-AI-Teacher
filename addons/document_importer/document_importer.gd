class_name AndroidDocumentImporter
extends RefCounted

signal import_started
signal import_completed(title: String, extracted_text: String, source_type: String)
signal import_failed(message: String)

const PLUGIN_NAME := "DocumentImporter"

var _plugin: Object

func _init() -> void:
    if Engine.has_singleton(PLUGIN_NAME):
        _plugin = Engine.get_singleton(PLUGIN_NAME)
        _plugin.document_import_started.connect(_on_import_started)
        _plugin.document_import_completed.connect(_on_import_completed)
        _plugin.document_import_failed.connect(_on_import_failed)

func is_available() -> bool:
    return _plugin != null

func open_document_picker() -> bool:
    if _plugin == null:
        return false
    _plugin.openDocumentPicker()
    return true

func _on_import_started() -> void:
    import_started.emit()

func _on_import_completed(title: String, extracted_text: String, source_type: String) -> void:
    import_completed.emit(title, extracted_text, source_type)

func _on_import_failed(message: String) -> void:
    import_failed.emit(message)
