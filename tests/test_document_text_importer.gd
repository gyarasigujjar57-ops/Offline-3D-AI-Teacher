extends SceneTree

func _initialize() -> void:
	var store := TeacherStudyStore.new(TeacherStudyStore.OFFLINE)
	var marker := "document-import-test-%d" % Time.get_ticks_usec()
	var note_id := DocumentTextImporter.import_text(
		store,
		marker,
		"  पहला अनुच्छेद।  \r\n\r\n दूसरा अनुच्छेद। ",
		"pdf_ocr"
	)
	if not _check(not note_id.is_empty(), "Extracted document text should be saved"):
		return
	var saved := store.get_note(note_id)
	if not _check(saved.get("text", "") == "पहला अनुच्छेद।\n\nदूसरा अनुच्छेद।", "Whitespace normalization must preserve blank paragraph lines"):
		return
	if not _check(saved.get("source_type", "") == "pdf_ocr", "Import source should be retained"):
		return
	if not _check(DocumentTextImporter.import_text(store, "", "कुछ पाठ", "pdf_ocr").is_empty(), "Empty title must be rejected"):
		return
	if not _check(DocumentTextImporter.import_text(store, marker, "कुछ पाठ", "unknown").is_empty(), "Unknown source type must be rejected"):
		return
	if not _check(DocumentTextImporter.import_text(store, marker, "x".repeat(DocumentTextImporter.MAX_TEXT_CHARACTERS + 1), "text_import").is_empty(), "Oversized text must be rejected"):
		return
	if not _check(DocumentTextImporter.import_text(null, marker, "कुछ पाठ", "text_import").is_empty(), "Missing store must be rejected"):
		return
	if not _check(store.delete_note(note_id), "Test note should be removable"):
		return
	print("PASS: document text normalization, source tagging, validation and store integration.")
	quit(0)

func _check(condition: bool, message: String) -> bool:
	if condition:
		return true
	push_error("FAIL: " + message)
	quit(1)
	return false
