extends Control

const HUB_SCENE := preload("res://scenes/teacher_hub.tscn")

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("#101827")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 500)
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	panel.add_child(column)

	var title := Label.new()
	title.text = "3D AI TEACHER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "अपना शिक्षक चुनें"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 22)
	column.add_child(subtitle)

	_add_teacher_card(column, "ONLINE TEACHER", "इंटरनेट के साथ पढ़ाई और ऑनलाइन AI सुविधाएँ", TeacherStudyStore.ONLINE)
	_add_teacher_card(column, "OFFLINE TEACHER", "बिना इंटरनेट के उपलब्ध स्थानीय पढ़ाई और नोट्स", TeacherStudyStore.OFFLINE)

	var note := Label.new()
	note.text = "दोनों शिक्षकों के नोट्स और डेटा अलग-अलग सुरक्षित रहते हैं।"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(note)

func _add_teacher_card(parent: VBoxContainer, heading: String, detail: String, profile: String) -> void:
	var card := PanelContainer.new()
	parent.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	card.add_child(content)
	var title := Label.new()
	title.text = heading
	title.add_theme_font_size_override("font_size", 24)
	content.add_child(title)
	var description := Label.new()
	description.text = detail
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(description)
	var open := Button.new()
	open.text = "इस शिक्षक को खोलें"
	open.custom_minimum_size.y = 48
	open.pressed.connect(_open_teacher.bind(profile))
	content.add_child(open)

func _open_teacher(profile: String) -> void:
	var hub := HUB_SCENE.instantiate()
	hub.teacher_profile = profile
	get_tree().root.add_child(hub)
	get_tree().current_scene = hub
	queue_free()
