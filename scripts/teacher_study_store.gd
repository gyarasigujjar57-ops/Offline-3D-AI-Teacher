extends RefCounted
class_name TeacherStudyStore

# Each teacher owns a separate local JSON store.
# Online and Offline stores never share data unless copy_note_to() is called.

const ONLINE := "online"
const OFFLINE := "offline"

var teacher_id: String
var _notes: Array[Dictionary] = []

func _init(profile: String = OFFLINE) -> void:
	if profile != ONLINE and profile != OFFLINE:
		push_error("TeacherStudyStore: profile must be online or offline.")
		teacher_id = OFFLINE
	else:
		teacher_id = profile
	load_store()

func _store_path() -> String:
	return "user://%s_teacher/study_notes.json" % teacher_id

func load_store() -> bool:
	_notes.clear()
	var path := _store_path()
	if not FileAccess.file_exists(path):
		return true
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("TeacherStudyStore: could not open %s" % path)
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_ARRAY:
		push_warning("TeacherStudyStore: invalid notes file for %s" % teacher_id)
		return false
	for item in parsed:
		if typeof(item) == TYPE_DICTIONARY and item.has("id") and item.has("title") and item.has("text"):
			_notes.append(item)
	return true

func add_note(title: String, text: String, source_type: String = "text") -> String:
	var clean_title := title.strip_edges()
	var clean_text := text.strip_edges()
	if clean_title.is_empty() or clean_text.is_empty():
		return ""
	var note_id := "%s-%d" % [teacher_id, Time.get_ticks_usec()]
	_notes.append({
		"id": note_id,
		"title": clean_title,
		"text": clean_text,
		"source_type": source_type,
		"created_unix": int(Time.get_unix_time_from_system())
	})
	if not _save():
		_notes.pop_back()
		return ""
	return note_id

func get_notes() -> Array[Dictionary]:
	return _notes.duplicate(true)

func get_note(note_id: String) -> Dictionary:
	for note in _notes:
		if str(note.id) == note_id:
			return note.duplicate(true)
	return {}

func update_note(note_id: String, title: String, text: String) -> bool:
	var clean_title := title.strip_edges()
	var clean_text := text.strip_edges()
	if clean_title.is_empty() or clean_text.is_empty():
		return false
	for index in range(_notes.size()):
		if str(_notes[index].get("id", "")) == note_id:
			var previous: Dictionary = _notes[index].duplicate(true)
			_notes[index]["title"] = clean_title
			_notes[index]["text"] = clean_text
			if _save():
				return true
			_notes[index] = previous
			return false
	return false

func delete_note(note_id: String) -> bool:
	for index in range(_notes.size()):
		if str(_notes[index].id) == note_id:
			var removed: Dictionary = _notes[index]
			_notes.remove_at(index)
			if _save():
				return true
			_notes.insert(index, removed)
			return false
	return false

func copy_note_to(target: TeacherStudyStore, note_id: String) -> String:
	if target == null or target == self or target.teacher_id == teacher_id:
		return ""
	var source := get_note(note_id)
	if source.is_empty():
		return ""
	# Copy creates a new record in the destination; the original is untouched.
	return target.add_note(
		str(source.title),
		str(source.text),
		str(source.get("source_type", "text"))
	)

func _save() -> bool:
	var directory := "user://%s_teacher" % teacher_id
	var absolute_directory := ProjectSettings.globalize_path(directory)
	var error := DirAccess.make_dir_recursive_absolute(absolute_directory)
	if error != OK:
		push_warning("TeacherStudyStore: cannot create profile directory (%d)." % error)
		return false
	var file := FileAccess.open(_store_path(), FileAccess.WRITE)
	if file == null:
		push_warning("TeacherStudyStore: cannot write notes (%d)." % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(_notes, "\t"))
	return file.get_error() == OK
