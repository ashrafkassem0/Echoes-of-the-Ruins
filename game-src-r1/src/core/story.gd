extends Node

signal chapter_finished

const STORY_PATH := "res://data/story/ch1.json"

var current_beat := ""
var _beats: Array = []


func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(STORY_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Story: cannot read " + STORY_PATH)
		return
	_beats = data["beats"]
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--beat="):
			start_beat.call_deferred(arg.trim_prefix("--beat="))


func beat_ids() -> Array:
	var ids := []
	for b in _beats:
		ids.append(b["id"])
	return ids


func beat_info(beat_id: String) -> Dictionary:
	for b in _beats:
		if b["id"] == beat_id:
			return b
	return {}


func start_beat(beat_id: String, change_scene: bool = true) -> void:
	var info := beat_info(beat_id)
	if info.is_empty():
		push_error("Story: unknown beat " + beat_id)
		return
	current_beat = beat_id
	GameState.set_time_slot(info["slot"])
	EventBus.beat_started.emit(beat_id)
	if change_scene and SceneRouter.current_scene_name() != info["scene"]:
		SceneRouter.go(info["scene"], info["spawn"])


func advance(change_scene: bool = true) -> void:
	var ids := beat_ids()
	var i := ids.find(current_beat)
	if i + 1 >= ids.size():
		current_beat = ""
		chapter_finished.emit()
		return
	start_beat(ids[i + 1], change_scene)


func debug_next_beat() -> void:
	if current_beat == "":
		start_beat(beat_ids()[0])
	else:
		advance()


func apply_sets(sets: Dictionary) -> void:
	for key in sets:
		var value = sets[key]
		if typeof(value) == TYPE_DICTIONARY and value.has("add"):
			QuestState.set_flag(key, int(QuestState.get_flag(key)) + int(value["add"]))
		else:
			QuestState.set_flag(key, value)