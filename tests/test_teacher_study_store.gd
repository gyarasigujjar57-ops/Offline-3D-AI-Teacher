extends SceneTree

func _initialize() -> void:
	var online := TeacherStudyStore.new(TeacherStudyStore.ONLINE)
	var offline := TeacherStudyStore.new(TeacherStudyStore.OFFLINE)

	var marker := "isolation-test-%d" % Time.get_ticks_usec()
	var online_id := online.add_note(marker, "Online-only note body")
	assert(not online_id.is_empty(), "Online note should save")
	assert(online.get_note(online_id).get("text", "") == "Online-only note body")
	assert(offline.get_notes().is_empty(), "Offline teacher must not see online notes")
	assert(online.update_note(online_id, marker + " edited", "Updated online note body"), "Online note should update")
	assert(online.get_note(online_id).get("text", "") == "Updated online note body", "Updated text should persist")
	assert(not offline.update_note(online_id, "wrong teacher", "wrong body"), "Other teacher cannot update this note")

	var copied_id := online.copy_note_to(offline, online_id)
	assert(not copied_id.is_empty(), "Explicit note copy should succeed")
	assert(offline.get_note(copied_id).get("text", "") == "Updated online note body")
	assert(not online.get_note(online_id).is_empty(), "Copy must preserve the source note")

	assert(offline.delete_note(copied_id), "Copied note should be deletable")
	assert(not offline.delete_note(copied_id), "Deleting a missing note should fail")
	assert(online.delete_note(online_id), "Source note should be deletable")

	print("PASS: Online/Offline note isolation, explicit copy, and delete.")
	quit(0)
