extends Node

const CONFIG_DIR := "res://data/config/"

var _cache: Dictionary = {}


func get_value(file: String, key: String):
	if not _cache.has(file):
		_cache[file] = _load(file)
	var node = _cache[file]
	for part in key.split("."):
		if typeof(node) != TYPE_DICTIONARY or not node.has(part):
			push_error("Config: missing key %s in %s" % [key, file])
			return null
		node = node[part]
	return node


func reload() -> void:
	_cache.clear()


func _load(file: String) -> Dictionary:
	var path := CONFIG_DIR + file + ".json"
	if not FileAccess.file_exists(path):
		push_error("Config: missing file %s" % path)
		return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Config: cannot parse %s" % path)
		return {}
	return data