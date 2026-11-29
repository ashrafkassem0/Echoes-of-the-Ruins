extends Node


func _reset() -> void:
	QuestState.reset()
	Story.current_beat = ""


func _village() -> Node:
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	return s


func test_evening_state_encouraged():
	_reset()
	Story.apply_sets({"encouraged_basil": true, "bridge_stopped": true, "bridge_method": "safe"})
	Story.current_beat = "what_changed"
	var s := _village()
	s.get_node("VillageState").apply()
	var ok: bool = s.get_node("Blueprint").visible and s.get_node("SalmaVillage").visible and is_equal_approx(s.get_node("BridgeArms").angle, float(Config.get_value("gameplay", "bridge_frozen_deg")))
	s.free()
	_reset()
	return ok


func test_evening_state_not_encouraged():
	_reset()
	Story.apply_sets({"bridge_stopped": true, "bridge_method": "shortcut"})
	Story.current_beat = "what_changed"
	var s := _village()
	s.get_node("VillageState").apply()
	var ok: bool = not s.get_node("Blueprint").visible and s.get_node("ToolInScrap").visible
	s.free()
	_reset()
	return ok


func test_ammar_line_both_paths_todo():
	for m in ["safe", "shortcut"]:
		_reset()
		Story.apply_sets({"bridge_method": m})
		var last := [{}]
		var cb := func(n): last[0] = n
		Dialogue.line_shown.connect(cb)
		Dialogue.start("ammar_evening")
		Dialogue.line_shown.disconnect(cb)
		Dialogue.advance()
		if last[0].get("text_ar") != "[[TODO:E04-AMMAR]]":
			return "path " + m
	_reset()
	return true