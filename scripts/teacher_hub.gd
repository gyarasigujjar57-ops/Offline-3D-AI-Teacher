extends Control

const HOME_SCENE := preload("res://scenes/main.tscn")
var teacher_profile: String = TeacherStudyStore.OFFLINE
var store: TeacherStudyStore
var title_input: LineEdit
var note_input: TextEdit
var notes_list: ItemList
var copy_target: OptionButton
var status: Label

func _ready() -> void:
	store = TeacherStudyStore.new(teacher_profile)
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
	description.text = "इस शिक्षक के नोट्स अलग स्टोर में सेव होते हैं।"
	root.add_child(description)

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
	var save := Button.new()
	save.text = "नोट सेव करें"
	save.pressed.connect(_save_note)
	form.add_child(save)

	var copy_row := HBoxContainer.new()
	root.add_child(copy_row)
	var copy_label := Label.new()
	copy_label.text = "इस शिक्षक के सभी नोट दूसरे शिक्षक में कॉपी करें:"
	copy_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy_row.add_child(copy_label)
	copy_target = OptionButton.new()
	copy_target.add_item("दूसरे शिक्षक में कॉपी")
	copy_row.add_child(copy_target)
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

func _refresh_notes() -> void:
	notes_list.clear()
	for note in store.get_notes():
		notes_list.add_item(str(note.get("title", "बिना शीर्षक")))

func _save_note() -> void:
	var note_id := store.add_note(title_input.text, note_input.text)
	if note_id.is_empty():
		status.text = "सेव नहीं हुआ: शीर्षक और नोट्स दोनों भरें, फिर दोबारा कोशिश करें।"
		return
	title_input.clear()
	note_input.clear()
	_refresh_notes()
	status.text = "नोट सेव हो गया।"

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
