extends Node


func test_schedules_valid():
	var scenes := ["home", "village", "bridge"]
	var states := ["idle", "work", "sleep"]
	var slots: Array = Config.get_value("world", "time_slots")
	for npc in ["maha", "ammar", "basil"]:
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/schedules/%s.json" % npc))
		if typeof(data) != TYPE_DICTIONARY or data.get("npc") != npc:
			return "bad file for " + npc
		for slot in slots:
			if not data["slots"].has(slot):
				return "%s missing slot %s" % [npc, slot]
			var row: Dictionary = data["slots"][slot]
			var parts: PackedStringArray = row["anchor"].split("/")
			if parts.size() != 2 or not scenes.has(parts[0]):
				return "%s bad anchor %s" % [npc, row["anchor"]]
			if not states.has(row["state"]):
				return "%s bad state %s" % [npc, row["state"]]
	return true


func test_village_anchors_exist():
	var s: Node = load("res://scenes/village.tscn").instantiate()
	var missing: Array = []
	for npc in ["ammar", "basil"]:
		var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/schedules/%s.json" % npc))
		for slot in data["slots"]:
			var parts: PackedStringArray = data["slots"][slot]["anchor"].split("/")
			if parts[0] == "village" and not s.has_node("Markers/" + parts[1]):
				missing.append(parts[1])
	s.free()
	return true if missing.is_empty() else "missing village markers: " + str(missing)