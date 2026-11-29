extends Node

signal flag_changed(flag_name: String, value)

const QUEST_PATH := "res://data/quests/ch1.json"

var _defaults: Dictionary = {}
var _allowed: Dictionary = {}
var _flags: Dictionary = {}


func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(QUEST_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("QuestState: cannot read " + QUEST_PATH)
		return
	_defaults = data.get("flags", {})
	_allowed = data.get("allowed", {})
	reset()


func reset() -> void:
	_flags = _defaults.duplicate(true)
	if _flags.get("water_days_left") == null:
		_flags["water_days_left"] = Config.get_value("world", "water_days_start")


func has_flag(flag_name: String) -> bool:
	return _flags.has(flag_name)


func get_flag(flag_name: String):
	if not _flags.has(flag_name):
		push_error("QuestState: unknown flag " + flag_name)
		return null
	return _flags[flag_name]


func set_flag(flag_name: String, value) -> bool:
	if not _flags.has(flag_name):
		push_error("QuestState: unknown flag " + flag_name)
		return false
	if _allowed.has(flag_name) and value != null and not _allowed[flag_name].has(value):
		push_error("QuestState: value not allowed for " + flag_name)
		return false
	_flags[flag_name] = value
	flag_changed.emit(flag_name, value)
	return true


func get_all() -> Dictionary:
	return _flags.duplicate(true)


func load_all(saved: Dictionary) -> void:
	reset()
	for key in saved:
		if _flags.has(key):
			_flags[key] = saved[key]
			flag_changed.emit(key, saved[key])