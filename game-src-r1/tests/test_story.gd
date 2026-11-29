extends Node


func after_each() -> void:
	Story.current_beat = ""
	QuestState.reset()
	GameState.set_time_slot("night")


func test_eleven_beats_in_order():
	var ids := Story.beat_ids()
	after_each()
	return ids.size() == 11 and ids[0] == "opening" and ids[10] == "while_all_sleep"


func test_start_beat_sets_slot_and_emits():
	var got := [""]
	var cb := func(id): got[0] = id
	EventBus.beat_started.connect(cb)
	Story.start_beat("safe_method", false)
	EventBus.beat_started.disconnect(cb)
	var ok: bool = got[0] == "safe_method" and GameState.time_slot == "day"
	after_each()
	return ok


func test_advance_goes_to_next_without_scene_change():
	Story.start_beat("safe_method", false)
	Story.advance(false)
	var ok: bool = Story.current_beat == "first_echo"
	after_each()
	return ok


func test_last_beat_finishes_chapter():
	var got := [false]
	var cb := func(): got[0] = true
	Story.chapter_finished.connect(cb)
	Story.current_beat = "while_all_sleep"
	Story.advance()
	Story.chapter_finished.disconnect(cb)
	var ok: bool = got[0] and Story.current_beat == ""
	after_each()
	return ok


func test_apply_sets_value_and_add():
	var start := int(QuestState.get_flag("water_days_left"))
	Story.apply_sets({"bridge_method": "safe", "water_days_left": {"add": -1}})
	var ok: bool = QuestState.get_flag("bridge_method") == "safe" and int(QuestState.get_flag("water_days_left")) == start - 1
	after_each()
	return ok


func test_beat_runs_once_when_started():
	var b := Beat.new()
	b.beat_id = "silence"
	add_child(b)
	Story.start_beat("silence", false)
	Story.start_beat("silence", false)
	var ok: bool = b._ran
	b.free()
	after_each()
	return ok