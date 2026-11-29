class_name CommandParser
extends RefCounted

var _regex := RegEx.new()


func _init() -> void:
	_regex.compile("[^a-z0-9 ]")


func normalize(text: String) -> String:
	var t := _regex.sub(text.to_lower(), "", true)
	while t.contains("  "):
		t = t.replace("  ", " ")
	return t.strip_edges()


func match_command(text: String) -> String:
	var heard := normalize(text)
	if heard == "":
		return ""
	var commands: Dictionary = Config.get_value("voice", "commands")
	var fuzzy = Config.get_value("voice", "fuzzy_max_edit_distance")
	for command_id in commands:
		for alias in commands[command_id]["aliases"]:
			var a := normalize(alias)
			if heard == a:
				return command_id
			if fuzzy != null and edit_distance(heard, a) <= int(fuzzy):
				return command_id
	return ""


func edit_distance(a: String, b: String) -> int:
	var prev: Array = []
	for j in b.length() + 1:
		prev.append(j)
	for i in a.length():
		var cur: Array = [i + 1]
		for j in b.length():
			var cost := 0 if a[i] == b[j] else 1
			cur.append(mini(mini(cur[j] + 1, prev[j + 1] + 1), prev[j] + cost))
		prev = cur
	return prev[b.length()]