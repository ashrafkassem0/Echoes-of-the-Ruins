extends Node


func test_confession_sets_flag():
	QuestState.reset()
	NpcMemory.reset()
	Dialogue.start("silence")
	Dialogue.advance()
	Dialogue.choose(0)
	var ok: bool = QuestState.get_flag("told_maha_about_voice") == true and NpcMemory.has_event("maha", "told_about_voice") and not Dialogue.active
	QuestState.reset()
	NpcMemory.reset()
	return ok


func test_only_one_choice():
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/ch1/silence.json"))
	var n: Dictionary = d["nodes"]["answer"]
	return n["choices"].size() == 1 and not n.has("timeout")


func test_home_has_silence_beat():
	var s: Node = load("res://scenes/home.tscn").instantiate()
	var ok: bool = s.has_node("BeatSilence")
	s.free()
	return ok