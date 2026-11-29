extends Node

const ORDER := [
	"opening", "three_minutes", "bread_and_news", "bridge_stops", "safe_method",
	"first_echo", "guard_unit", "who_signed", "what_changed", "silence", "while_all_sleep",
]
const NODES := {
	"opening": ["home", "BeatOpening"],
	"three_minutes": ["home", "BeatThreeMinutes"],
	"bread_and_news": ["village", "BeatBreadAndNews"],
	"bridge_stops": ["bridge", "BeatBridgeStops"],
	"safe_method": ["bridge", "BeatSafeMethod"],
	"first_echo": ["bridge", "BeatFirstEcho"],
	"guard_unit": ["bridge", "BeatGuardUnit"],
	"who_signed": ["bridge", "BeatWhoSigned"],
	"what_changed": ["village", "BeatWhatChanged"],
	"silence": ["home", "BeatSilence"],
	"while_all_sleep": ["home", "BeatWhileAllSleep"],
}
const DIALOGUE := [
	"opening", "maha_morning", "basil_try", "bridge_stops", "box_ask", "ammar_method",
	"unit_ready", "manual", "first_try", "not_clear", "pump_on", "who_signed",
	"basil_worked", "ammar_evening", "silence", "layan_night",
]
const FORBIDDEN := ["The bridge didn't move last night. Strange, right?", "I can fix it."]


func _reset() -> void:
	Story.current_beat = ""
	QuestState.reset()
	GameState.set_time_slot("night")


func test_eleven_beats_match_story():
	return Story.beat_ids() == ORDER


func test_beat_nodes_in_scenes():
	var loaded := {}
	for beat_id in ORDER:
		var pair: Array = NODES[beat_id]
		var scene_name: String = pair[0]
		if not loaded.has(scene_name):
			loaded[scene_name] = load("res://scenes/%s.tscn" % scene_name).instantiate()
		if loaded[scene_name].get_node_or_null(pair[1]) == null:
			for n in loaded.values():
				n.free()
			return scene_name + " missing " + pair[1]
	for n in loaded.values():
		n.free()
	return true


func test_advance_emits_chapter_finished():
	_reset()
	var got := [false]
	var cb := func(): got[0] = true
	Story.chapter_finished.connect(cb)
	Story.start_beat("opening", false)
	for _i in range(ORDER.size()):
		Story.advance(false)
	Story.chapter_finished.disconnect(cb)
	var ok: bool = got[0] and Story.current_beat == ""
	_reset()
	return ok


func test_main_scene_is_menu():
	return str(ProjectSettings.get_setting("application/run/main_scene")) == "res://src/ui/main_menu.tscn"


func test_red_pulse_key_is_r():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/config/input.json"))
	return data["actions"]["cmd_red_pulse"] == ["R"]


func test_dialogue_files_exist():
	var missing: Array = []
	for id in DIALOGUE:
		var path := "res://data/dialogue/ch1/%s.json" % id
		if not FileAccess.file_exists(path):
			missing.append(id)
	return true if missing.is_empty() else str(missing)


func test_forbidden_lines_absent():
	var dir := DirAccess.open("res://data/dialogue/ch1")
	if dir == null:
		return "no dialogue dir"
	for f in dir.get_files():
		var t := FileAccess.get_file_as_string("res://data/dialogue/ch1/" + f)
		for x in FORBIDDEN:
			if t.contains(x):
				return f
	var phrases := FileAccess.get_file_as_string("res://data/phrases/ch1.json")
	for x in FORBIDDEN:
		if phrases.contains(x):
			return "ch1.json"
	return true


func test_playtest_file_exists():
	return FileAccess.file_exists("res://PLAYTEST.md")