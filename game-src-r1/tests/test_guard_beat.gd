extends Node


func test_bridge_guard_starts_asleep():
	var s: Node = load("res://scenes/bridge.tscn").instantiate()
	var ok: bool = s.has_node("BeatGuardUnit") and s.get_node("GuardUnit").active == false
	s.free()
	return ok


func test_warning_text_from_phrases():
	return Phrases.text("P10") != ""