extends Control

const HOME_SCENE := preload("res://scenes/main.tscn")
const CLASSROOM_SCENE := preload("res://scenes/classroom.tscn")
var teacher_profile: String = TeacherStudyStore.OFFLINE
var store: TeacherStudyStore
var title_input: LineEdit
var note_input: TextEdit
var notes_list: ItemList
var status: Label
var document_importer: AndroidDocumentImporter
var pending_source_type: String = ""
var teacher_voice: AndroidTeacherVoice
var voice_status: Label
var voice_test_button: Button
var offline_ai: AndroidOfflineTeacherAI
var ai_status: Label
var ai_question: TextEdit
var ai_answer: RichTextLabel
var ai_ask_button: Button
var selected_model_path := ""

func _ready() -> void:
	store = TeacherStudyStore.new(teacher_profile)
	document_importer = AndroidDocumentImporter.new()
	document_importer.import_started.connect(_on_document_import_started)
	document_importer.import_completed.connect(_on_document_import_completed)
	document_importer.import_failed.connect(_on_document_import_failed)
	document_importer.pages_ready.connect(_on_document_pages_ready)
	if teacher_profile == TeacherStudyStore.OFFLINE:
		offline_ai = AndroidOfflineTeacherAI.new()
		offline_ai.model_selected.connect(_on_ai_model_selected)
		offline_ai.picker_started.connect(func() -> void: _set_ai_status("फोन से .litertlm मॉडल चुनें…"))
		offline_ai.picker_failed.connect(_on_ai_error)
		offline_ai.ready_changed.connect(_on_ai_ready_changed)
		offline_ai.token_received.connect(_on_ai_token)
		offline_ai.generation_completed.connect(_on_ai_completed)
		offline_ai.ai_error.connect(_on_ai_error)
		_load_saved_model_path()
	teacher_voice = AndroidTeacherVoice.new()
	teacher_voice.ready_changed.connect(_on_voice_ready_changed)
	teacher_voice.speech_started.connect(func() -> void: _set_voice_status("Hindi voice बोल रहा है…"))
	teacher_voice.speech_completed.connect(func() -> void: _set_voice_status("Hindi voice test पूरा हुआ।"))
	teacher_voice.speech_error.connect(_on_voice_error)
	_build_ui()
	_refresh_notes()

func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header := HBoxContainer.new()
	root.add_child(header)
	var back := Button.new()
	back.text = "← शिक्षक चुनें"
	back.pressed.connect(_go_home)
	header.add_child(back)
	var heading := Label.new()
	heading.text = "ONLINE TEACHER" if teacher_profile == TeacherStudyStore.ONLINE else "OFFLINE TEACHER"
	heading.add_theme_font_size_override("font_size", 26)
	heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(heading)

	var description := Label.new()
	description.text = "नोट्स लिखें, सेव करें, बदलें, हटाएँ और दूसरे शिक्षक में कॉपी करें। Android पर PDF/फोटो/TXT इम्पोर्ट का विकल्प build जाँच के बाद सक्रिय होगा। Offline AI के लिए compatible .litertlm मॉडल चुनें। टेस्ट जनरेशन अभी बाकी है।"
	root.add_child(description)

	var voice_heading := Label.new()
	voice_heading.text = "Hindi Voice — डिवाइस की Text-to-Speech आवाज़"
	voice_heading.add_theme_font_size_override("font_size", 18)
	root.add_child(voice_heading)
	var voice_row := HBoxContainer.new()
	root.add_child(voice_row)
	voice_test_button = Button.new()
	voice_test_button.text = "Hindi Voice Test"
	voice_test_button.disabled = not teacher_voice.is_ready()
	voice_test_button.pressed.connect(_test_hindi_voice)
	voice_row.add_child(voice_test_button)
	var voice_stop_button := Button.new()
	voice_stop_button.text = "आवाज़ रोकें"
	voice_stop_button.pressed.connect(_stop_hindi_voice)
	voice_row.add_child(voice_stop_button)
	voice_status = Label.new()
	voice_status.text = _voice_initial_status()
	root.add_child(voice_status)

	if teacher_profile == TeacherStudyStore.OFFLINE:
		var classroom_button := Button.new()
		classroom_button.text = "3D Classroom में पढ़ाई करें"
		classroom_button.custom_minimum_size.y = 48
		classroom_button.pressed.connect(_open_classroom)
		root.add_child(classroom_button)
		_add_offline_ai_section(root)

	var form := VBoxContainer.new()
	root.add_child(form)
	var title_label := Label.new()
	title_label.text = "नोट का शीर्षक"
	form.add_child(title_label)
	title_input = LineEdit.new()
	title_input.placeholder_text = "जैसे: भारत का भूगोल"
	form.add_child(title_input)
	var body_label := Label.new()
	body_label.text = "नोट्स लिखें"
	form.add_child(body_label)
	note_input = TextEdit.new()
	note_input.custom_minimum_size = Vector2(0, 130)
	note_input.placeholder_text = "यहाँ अपना नोट लिखें..."
	form.add_child(note_input)
	var import_button := Button.new()
	import_button.text = "PDF / फोटो / TXT इम्पोर्ट करें"
	import_button.disabled = not document_importer.is_available()
	import_button.pressed.connect(_open_document_importer)
	form.add_child(import_button)
	var save := Button.new()
	save.text = "नोट सेव करें"
	save.pressed.connect(_save_note)
	form.add_child(save)
	var update := Button.new()
	update.text = "चुने हुए नोट में बदलाव सेव करें"
	update.pressed.connect(_update_selected_note)
	form.add_child(update)

	var copy_row := HBoxContainer.new()
	root.add_child(copy_row)
	var copy_label := Label.new()
	copy_label.text = "इस शिक्षक के सभी नोट दूसरे शिक्षक में कॉपी करें:"
	copy_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_row.add_child(copy_label)
	var copy_button := Button.new()
	copy_button.text = "कॉपी करें"
	copy_button.pressed.connect(_copy_all_notes)
	copy_row.add_child(copy_button)

	var list_heading := Label.new()
	list_heading.text = "सेव किए गए नोट्स"
	list_heading.add_theme_font_size_override("font_size", 20)
	root.add_child(list_heading)
	notes_list = ItemList.new()
	notes_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	notes_list.item_selected.connect(_load_selected_note)
	root.add_child(notes_list)
	var actions := HBoxContainer.new()
	root.add_child(actions)
	var delete_button := Button.new()
	delete_button.text = "चुना हुआ नोट हटाएँ"
	delete_button.pressed.connect(_delete_selected)
	actions.add_child(delete_button)
	status = Label.new()
	status.text = "नोट्स इसी शिक्षक के डिवाइस स्टोरेज में रहते हैं।"
	root.add_child(status)


func _add_offline_ai_section(root: VBoxContainer) -> void:
	var heading := Label.new()
	heading.text = "Offline AI Teacher — लोकल मॉडल"
	heading.add_theme_font_size_override("font_size", 20)
	root.add_child(heading)
	var model_row := HBoxContainer.new()
	root.add_child(model_row)
	var pick := Button.new()
	pick.text = "फोन से AI Model चुनें (.litertlm)"
	pick.disabled = offline_ai == null or not offline_ai.is_available()
	pick.pressed.connect(_pick_offline_model)
	model_row.add_child(pick)
	ai_status = Label.new()
	ai_status.text = "मॉडल नहीं चुना गया। Compatible .litertlm फाइल चुनें।"
	root.add_child(ai_status)
	if not selected_model_path.is_empty():
		_set_ai_status("सेव किया मॉडल मिला। लोड किया जा रहा है…")
		offline_ai.load_model(selected_model_path)
	var question_label := Label.new()
	question_label.text = "अपने Notes से सवाल पूछें"
	root.add_child(question_label)
	ai_question = TextEdit.new()
	ai_question.custom_minimum_size = Vector2(0, 70)
	ai_question.placeholder_text = "जैसे: इस अध्याय को शुरुआत से पढ़ाओ…"
	root.add_child(ai_question)
	ai_ask_button = Button.new()
	ai_ask_button.text = "Offline Teacher से पढ़ो"
	ai_ask_button.disabled = true
	ai_ask_button.pressed.connect(_ask_offline_teacher)
	root.add_child(ai_ask_button)
	ai_answer = RichTextLabel.new()
	ai_answer.custom_minimum_size = Vector2(0, 150)
	ai_answer.fit_content = true
	ai_answer.scroll_active = true
	ai_answer.bbcode_enabled = false
	ai_answer.text = "AI का जवाब यहाँ दिखाई देगा।"
	root.add_child(ai_answer)

func _pick_offline_model() -> void:
	if offline_ai == null or not offline_ai.open_model_picker():
		_set_ai_status("इस Android build में AI model picker उपलब्ध नहीं है।")

func _on_ai_model_selected(path: String, display_name: String, size_bytes: int) -> void:
	selected_model_path = path
	var config := ConfigFile.new()
	config.set_value("offline_teacher", "model_path", path)
	var save_error := config.save("user://offline_teacher_model.cfg")
	if save_error != OK:
		_set_ai_status("मॉडल चुना गया, लेकिन उसका path सेव नहीं हुआ।")
	else:
		_set_ai_status("मॉडल चुना गया: %s (%.1f MB). लोड हो रहा है…" % [display_name, float(size_bytes) / 1048576.0])
	if offline_ai:
		offline_ai.load_model(path)

func _load_saved_model_path() -> void:
	var config := ConfigFile.new()
	if config.load("user://offline_teacher_model.cfg") == OK:
		selected_model_path = str(config.get_value("offline_teacher", "model_path", ""))

func _on_ai_ready_changed(is_ready: bool) -> void:
	if ai_ask_button:
		ai_ask_button.disabled = not is_ready
	_set_ai_status("Offline AI तैयार है।" if is_ready else "Offline AI मॉडल लोड नहीं हो पाया।")

func _ask_offline_teacher() -> void:
	if offline_ai == null or store == null:
		return
	var built := OfflineTeacherPrompt.build(ai_question.text, store.get_notes())
	if not bool(built.get("ok", false)):
		_set_ai_status("पहले Notes सेव करें और सवाल लिखें।")
		return
	ai_answer.text = ""
	ai_ask_button.disabled = true
	_set_ai_status("Offline AI जवाब बना रहा है…")
	if not offline_ai.ask(str(built.prompt)):
		ai_ask_button.disabled = false
		_set_ai_status("AI सवाल शुरू नहीं कर पाया।")

func _on_ai_token(chunk: String) -> void:
	if ai_answer:
		ai_answer.append_text(chunk)

func _on_ai_completed() -> void:
	if ai_ask_button:
		ai_ask_button.disabled = false
	_set_ai_status("जवाब पूरा हुआ।")

func _on_ai_error(message: String) -> void:
	_set_ai_status("Offline AI: " + message)
	if ai_ask_button:
		ai_ask_button.disabled = false

func _set_ai_status(message: String) -> void:
	if ai_status:
		ai_status.text = message

func _voice_initial_status() -> String:
	if not teacher_voice.is_available():
		return "इस Android build में Hindi voice bridge उपलब्ध नहीं है।"
	return "Hindi TTS तैयार है।" if teacher_voice.is_ready() else "Hindi TTS engine/voice की उपलब्धता जाँची जा रही है।"

func _set_voice_status(message: String) -> void:
	if voice_status:
		voice_status.text = message

func _on_voice_ready_changed(is_ready: bool) -> void:
	if voice_test_button:
		voice_test_button.disabled = not is_ready
	_set_voice_status("Hindi TTS तैयार है।" if is_ready else "इस डिवाइस में Hindi TTS voice उपलब्ध नहीं है। Android TTS settings जाँचें।")

func _on_voice_error(message: String) -> void:
	_set_voice_status(message)

func _test_hindi_voice() -> void:
	if teacher_voice == null or not teacher_voice.speak("नमस्ते! मैं आपका शिक्षक हूँ। आज हम पढ़ाई शुरू करेंगे।"):
		_set_voice_status("Hindi voice तैयार नहीं है। Android की Text-to-Speech settings में Hindi voice जाँचें।")
	else:
		_set_voice_status("Hindi voice शुरू हो रही है…")

func _stop_hindi_voice() -> void:
	if teacher_voice:
		teacher_voice.stop()
		_set_voice_status("आवाज़ रोक दी गई।")

func _refresh_notes() -> void:
	notes_list.clear()
	for note in store.get_notes():
		notes_list.add_item(str(note.get("title", "बिना शीर्षक")))

func _save_note() -> void:
	var note_id := ""
	if not pending_source_type.is_empty():
		note_id = DocumentTextImporter.import_text(store, title_input.text, note_input.text, pending_source_type)
	else:
		note_id = store.add_note(title_input.text, note_input.text)
	if note_id.is_empty():
		status.text = "सेव नहीं हुआ: शीर्षक और नोट्स दोनों भरें, फिर दोबारा कोशिश करें।"
		return
	title_input.clear()
	note_input.clear()
	pending_source_type = ""
	_refresh_notes()
	status.text = "नोट सेव हो गया।"

func _load_selected_note(index: int) -> void:
	var notes := store.get_notes()
	if index < 0 or index >= notes.size():
		return
	title_input.text = str(notes[index].get("title", ""))
	note_input.text = str(notes[index].get("text", ""))
	status.text = "नोट खुल गया है। बदलाव सेव करने के लिए नीचे वाला बटन दबाएँ।"

func _update_selected_note() -> void:
	var selected := notes_list.get_selected_items()
	if selected.is_empty():
		status.text = "बदलाव करने से पहले सूची से नोट चुनें।"
		return
	var notes := store.get_notes()
	var index: int = selected[0]
	if index < 0 or index >= notes.size():
		return
	var note_id := str(notes[index].get("id", ""))
	if store.update_note(note_id, title_input.text, note_input.text):
		_refresh_notes()
		notes_list.select(index)
		status.text = "नोट में बदलाव सेव हो गए।"
	else:
		status.text = "बदलाव सेव नहीं हुए। शीर्षक और नोट खाली न रखें।"

func _delete_selected() -> void:
	var selected := notes_list.get_selected_items()
	if selected.is_empty():
		status.text = "पहले सूची से एक नोट चुनें।"
		return
	var notes := store.get_notes()
	var index: int = selected[0]
	if index < 0 or index >= notes.size():
		return
	if store.delete_note(str(notes[index].get("id", ""))):
		_refresh_notes()
		status.text = "चुना हुआ नोट हट गया।"
	else:
		status.text = "नोट हटाया नहीं जा सका।"

func _copy_all_notes() -> void:
	var target_profile := TeacherStudyStore.OFFLINE if teacher_profile == TeacherStudyStore.ONLINE else TeacherStudyStore.ONLINE
	var target := TeacherStudyStore.new(target_profile)
	var copied := 0
	for note in store.get_notes():
		if not store.copy_note_to(target, str(note.get("id", ""))).is_empty():
			copied += 1
	# The destination store is separate; copy each source note into it.
	if copied == 0 and not store.get_notes().is_empty():
		status.text = "कॉपी नहीं हो सकी।"
	else:
		status.text = "%d नोट दूसरे शिक्षक में कॉपी हुए। मूल नोट सुरक्षित हैं।" % copied
		_refresh_notes()

func _go_home() -> void:
	get_tree().change_scene_to_packed(HOME_SCENE)


func _open_document_importer() -> void:
	if document_importer == null or not document_importer.open_document_picker():
		status.text = "Android इम्पोर्ट bridge इस build में उपलब्ध नहीं है।"
		return
	status.text = "फाइल चुनें…"

func _on_document_import_started() -> void:
	status.text = "फाइल पढ़ी जा रही है। बड़ी PDF में थोड़ा समय लग सकता है…"

func _on_document_import_completed(title: String, extracted_text: String, source_type: String) -> void:
	title_input.text = title.get_basename()
	note_input.text = extracted_text
	pending_source_type = source_type
	status.text = "टेक्स्ट निकला है। OCR की गलतियाँ जाँचकर 'नोट सेव करें' दबाएँ। अभी अपने-आप सेव नहीं हुआ।"

func _on_document_import_failed(message: String) -> void:
	status.text = "इम्पोर्ट नहीं हुआ: " + message

func _open_classroom() -> void:
	get_tree().change_scene_to_packed(CLASSROOM_SCENE)

func _on_document_pages_ready(title: String, pages: Array) -> void:
	var manifest_path := "user://imported_pdf_pages.json"
	var all_pages: Array = []
	if FileAccess.file_exists(manifest_path):
		var existing = JSON.parse_string(FileAccess.get_file_as_string(manifest_path))
		if typeof(existing) == TYPE_ARRAY:
			all_pages = existing
	for page in pages:
		if typeof(page) == TYPE_DICTIONARY:
			var entry: Dictionary = page.duplicate()
			entry["document_title"] = title
			all_pages.append(entry)
	var file := FileAccess.open(manifest_path, FileAccess.WRITE)
	if file == null:
		status.text = "PDF pages निकले, लेकिन page library सेव नहीं हुई।"
		return
	file.store_string(JSON.stringify(all_pages))
	file.close()
	status.text = "%d नए PDF pages सेव हुए। कुल उपलब्ध pages: %d।" % [pages.size(), all_pages.size()]
