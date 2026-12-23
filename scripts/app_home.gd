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
	panel.custom_minimum_size = Vector2(320, 0)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)

	var title := Label.new()
	title.text = "3D AI TEACHER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	column.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "अपना शिक्षक चुनें"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 21)
	column.add_child(subtitle)

	_add_teacher_card(column, "ONLINE TEACHER", "अभी उपलब्ध: अलग नोट्स सेव, बदलाव और दूसरे शिक्षक में कॉपी। ऑनलाइन AI और इंटरनेट रिसर्च अभी विकसित हो रहे हैं।", TeacherStudyStore.ONLINE)
	_add_teacher_card(column, "OFFLINE TEACHER", "अभी उपलब्ध: बिना इंटरनेट अलग नोट्स सेव, बदलाव और कॉपी। स्थानीय AI, PDF/फोटो OCR और पढ़ाने की सुविधाएँ अभी विकसित हो रही हैं।", TeacherStudyStore.OFFLINE)

	var note := Label.new()
	note.text = "दोनों शिक्षकों का डेटा अलग रहता है। कॉपी करने पर मूल नोट वहीं सुरक्षित रहता है।"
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
	title.add_theme_font_size_override("font_size", 21)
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
