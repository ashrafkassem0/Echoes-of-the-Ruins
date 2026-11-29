extends Node


func test_first_try_three_lines():
	var ids: Array = []
	var cb := func(n): ids.append(n.get("phrase_id"))
	Dialogue.line_shown.connect(cb)
	Dialogue.start("first_try")
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.line_shown.disconnect(cb)
	return ids == ["ch1.nader.redpulse.01", "P08", "ch1.nader.again.01"] and not Dialogue.active


func test_dialogue_files_exist():
	for id in ["unit_ready", "manual", "first_try", "not_clear", "pump_on"]:
		if not FileAccess.file_exists("res://data/dialogue/ch1/%s.json" % id):
			return "missing " + id
	return true


func test_bridge_has_hint_and_beat():
	var s: Node = load("res://scenes/bridge.tscn").instantiate()
	var ok: bool = s.has_node("UnitHint") and s.has_node("BeatFirstEcho") and not s.get_node("UnitHint").visible
	s.free()
	return ok