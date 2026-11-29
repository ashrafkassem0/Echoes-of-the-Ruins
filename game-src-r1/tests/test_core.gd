extends Node


func test_unknown_flag_rejected():
	QuestState.reset()
	return QuestState.set_flag("no_such_flag", true) == false


func test_water_starts_from_config():
	QuestState.reset()
	return QuestState.get_flag("water_days_left") == Config.get_value("world", "water_days_start")


func test_bridge_method_rejects_unknown_value():
	QuestState.reset()
	return QuestState.set_flag("bridge_method", "fast") == false and QuestState.get_flag("bridge_method") == null


func test_bridge_method_accepts_safe():
	QuestState.reset()
	var ok: bool = QuestState.set_flag("bridge_method", "safe")
	QuestState.reset()
	return ok


func test_flag_changed_emitted():
	QuestState.reset()
	var got: Array = []
	var cb := func(flag_name, value): got.append([flag_name, value])
	QuestState.flag_changed.connect(cb)
	QuestState.set_flag("encouraged_basil", true)
	QuestState.flag_changed.disconnect(cb)
	QuestState.reset()
	return got.size() == 1 and got[0][0] == "encouraged_basil" and got[0][1] == true


func test_time_slot_changed_emitted():
	var got: Array = []
	var cb := func(slot): got.append(slot)
	GameState.time_slot_changed.connect(cb)
	var ok: bool = GameState.set_time_slot("evening")
	GameState.time_slot_changed.disconnect(cb)
	GameState.set_time_slot("night")
	return ok and got == ["evening"]


func test_unknown_slot_rejected():
	return GameState.set_time_slot("noon") == false


func test_save_round_trip():
	QuestState.reset()
	QuestState.set_flag("read_layan_letter", true)
	var saved := QuestState.get_all()
	QuestState.reset()
	QuestState.load_all(saved)
	var ok: bool = QuestState.get_flag("read_layan_letter") == true
	QuestState.reset()
	return ok