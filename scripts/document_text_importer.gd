extends RefCounted
class_name DocumentTextImporter

# Receives text extracted by a platform OCR/PDF adapter and saves it in the
# selected teacher's private note store. This script does not perform OCR.
const MAX_TEXT_CHARACTERS := 200000
const SUPPORTED_SOURCE_TYPES := ["image_ocr", "pdf_text", "pdf_ocr", "text_import"]

static func normalize_extracted_text(raw_text: String) -> String:
	var normalized := raw_text.replace("\r\n", "\n").replace("\r", "\n")
	var lines := normalized.split("\n", false)
	var cleaned_lines: PackedStringArray = []
	for line in lines:
		cleaned_lines.append(line.strip_edges())
	return "\n".join(cleaned_lines).strip_edges()

static func import_text(
	store: TeacherStudyStore,
	title: String,
	raw_text: String,
	source_type: String
) -> String:
	if store == null:
		return ""
	if not SUPPORTED_SOURCE_TYPES.has(source_type):
		return ""
	var clean_title := title.strip_edges()
	var clean_text := normalize_extracted_text(raw_text)
	if clean_title.is_empty() or clean_text.is_empty():
		return ""
	if clean_text.length() > MAX_TEXT_CHARACTERS:
		return ""
	return store.add_note(clean_title, clean_text, source_type)
