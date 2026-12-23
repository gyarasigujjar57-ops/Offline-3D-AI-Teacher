class_name AndroidDocumentImporter
extends RefCounted

signal import_started
signal import_completed(title: String, extracted_text: String, source_type: String)
signal import_failed(message: String)
signal pages_ready(title: String, pages: Array)

const PLUGIN_NAME := "DocumentImporter"

var _plugin: Object

func _init() -> void:
    if Engine.has_singleton(PLUGIN_NAME):
        _plugin = Engine.get_singleton(PLUGIN_NAME)
        _plugin.document_import_started.connect(_on_import_started)
        _plugin.document_import_completed.connect(_on_import_completed)
        _plugin.document_import_failed.connect(_on_import_failed)
        _plugin.document_pages_ready.connect(_on_pages_ready)

func is_available() -> bool:
    return _plugin != null

func open_document_picker() -> bool:
    if _plugin == null:
        return false
    _plugin.openDocumentPicker(OS.get_user_data_dir() + "/imported_pages")
    return true

func _on_import_started() -> void:
    import_started.emit()

func _on_import_completed(title: String, extracted_text: String, source_type: String) -> void:
    import_completed.emit(title, extracted_text, source_type)

func _on_import_failed(message: String) -> void:
    import_failed.emit(message)

func _on_pages_ready(title: String, pages_json: String) -> void:
    var parsed = JSON.parse_string(pages_json)
    if typeof(parsed) == TYPE_ARRAY:
        pages_ready.emit(title, parsed)
    else:
        import_failed.emit("PDF pages की सूची पढ़ी नहीं जा सकी।")
