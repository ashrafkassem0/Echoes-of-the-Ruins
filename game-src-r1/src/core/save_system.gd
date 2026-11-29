extends Node

const SAVE_PATH := "user://save_ch1.json"

var path := SAVE_PATH
var autosave := true


func _ready() -> void:
	EventBus.beat_started.connect(_on_beat_started)


func _in_tests() -> bool:
	var s := get_tree().current_scene
	return s != null and s.scene_file_path == "res://tests/run_tests.tscn"


func _on_beat_started(beat_id: String) -> void:
	if not autosave:
		return
	if _in_tests() and path == SAVE_PATH:
		return
	save_now(beat_id)


func save_now(beat_id: String) -> bool:
	var data := {
		"beat": beat_id,
		"flags": QuestState.get_all(),
		"memory": NpcMemory.get_all(),
		"journal": Journal.get_all(),
	}
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("SaveSystem: cannot write " + path)
		return false
	f.store_string(JSON.stringify(data, "  "))
	f.close()
	return true


func has_save() -> bool:
	return FileAccess.file_exists(path)


func read_save() -> Dictionary:
	if not has_save():
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("SaveSystem: bad save " + path)
		return {}
	return data


func apply(data: Dictionary) -> void:
	QuestState.load_all(data.get("flags", {}))
	NpcMemory.load_all(data.get("memory", {}))
	Journal.load_all(data.get("journal", {}))


func resume(change_scene: bool = true) -> bool:
	var data := read_save()
	if data.is_empty() or not data.has("beat"):
		return false
	apply(data)
	Story.start_beat(data["beat"], change_scene)
	return true


func clear_state() -> void:
	QuestState.reset()
	NpcMemory.reset()
	Journal.reset()


func new_game(change_scene: bool = true) -> void:
	clear_state()
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	Story.start_beat(Story.beat_ids()[0], change_scene)


func delete_save() -> void:
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))