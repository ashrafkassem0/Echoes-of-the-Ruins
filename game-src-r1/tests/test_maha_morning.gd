extends Node


func _reset() -> void:
	NpcMemory.reset()
	Journal.reset()
	QuestState.reset()


func test_busy_path_notes_once():
	_reset()
	Dialogue.start("maha_morning")
	Dialogue.advance()
	Dialogue.choose(0)
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.choose(0)
	var ok: bool = NpcMemory.has_event("maha", "lied_about_eating") and NpcMemory.has_event("maha", "said_busy") and Journal.notes == ["مها لاحظت."] and not Dialogue.active
	_reset()
	return ok


func test_silence_path():
	_reset()
	Dialogue.start("maha_morning")
	Dialogue.advance()
	Dialogue.choose(0)
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.on_timeout("silent")
	var ok: bool = NpcMemory.has_event("maha", "met_silence") and not NpcMemory.has_event("maha", "said_busy") and Journal.notes.has("مها لاحظت.") and not Dialogue.active
	_reset()
	return ok


func test_letter_read_sets_flag():
	_reset()
	Journal.add_item("layan_letter")
	Journal.read_item("layan_letter")
	var ok: bool = QuestState.get_flag("read_layan_letter") == true
	_reset()
	return ok