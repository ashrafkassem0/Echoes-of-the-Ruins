class_name ChapterState
extends RefCounted


static func after(beat_id: String) -> bool:
	var ids: Array = Story.beat_ids()
	return ids.find(Story.current_beat) > ids.find(beat_id)


static func pump_state_now() -> String:
	if after("first_echo"):
		return "limping" if QuestState.get_flag("bridge_method") == "shortcut" else "beating"
	if QuestState.get_flag("bridge_stopped"):
		return "silent"
	return "beating"


static func arms_deg_now() -> float:
	if after("what_changed"):
		return 0.0
	if QuestState.get_flag("bridge_stopped"):
		return float(Config.get_value("gameplay", "bridge_frozen_deg"))
	return 0.0