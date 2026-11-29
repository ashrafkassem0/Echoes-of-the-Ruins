extends Node

const TEST_PATH := "user://test_save.json"


func _use_test_path() -> void:
	SaveSystem.path = TEST_PATH
	SaveSystem.delete_save()


func _restore() -> void:
	SaveSystem.delete_save()
	SaveSystem.path = SaveSystem.SAVE_PATH
	SaveSystem.clear_state()
	Story.current_beat = ""
	GameState.set_time_slot("night")


func test_beat_start_writes_save():
	_use_test_path()
	Story.start_beat("first_echo", false)
	var data := SaveSystem.read_save()
	var ok: bool = data.get("beat") == "first_echo"
	_restore()
	return ok


func test_resume_restores_everything():
	_use_test_path()
	Story.apply_sets({"bridge_method": "shortcut"})
	NpcMemory.record("maha", "noticed")
	Journal.add_note("مها لاحظت.")
	Story.start_beat("what_changed", false)
	SaveSystem.clear_state()
	Story.current_beat = ""
	var resumed := SaveSystem.resume(false)
	var ok: bool = resumed and Story.current_beat == "what_changed" and QuestState.get_flag("bridge_method") == "shortcut" and NpcMemory.has_event("maha", "noticed") and Journal.notes.has("مها لاحظت.") and GameState.time_slot == "evening"
	_restore()
	return ok


func test_new_game_clears_and_starts_opening():
	_use_test_path()
	Story.apply_sets({"encouraged_basil": true})
	Story.start_beat("silence", false)
	SaveSystem.new_game(false)
	var ok: bool = QuestState.get_flag("encouraged_basil") == false and Story.current_beat == "opening"
	_restore()
	return ok


func test_no_real_save_written_in_tests():
	SaveSystem.path = SaveSystem.SAVE_PATH
	var before := FileAccess.file_exists(SaveSystem.SAVE_PATH)
	Story.start_beat("opening", false)
	var after := FileAccess.file_exists(SaveSystem.SAVE_PATH)
	Story.current_beat = ""
	GameState.set_time_slot("night")
	return before == after