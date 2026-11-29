extends Node


func _reset() -> void:
	QuestState.reset()
	NpcMemory.reset()
	Story.current_beat = ""


func test_try_it_sets_flag():
	_reset()
	Dialogue.start("basil_try")
	Dialogue.choose(0)
	var ok: bool = QuestState.get_flag("encouraged_basil") == true and NpcMemory.has_event("basil", "encouraged")
	_reset()
	return ok


func test_pass_keeps_flag_false():
	_reset()
	Dialogue.start("basil_try")
	Dialogue.choose(1)
	var ok: bool = QuestState.get_flag("encouraged_basil") == false and NpcMemory.has_event("basil", "passed")
	_reset()
	return ok


func test_board_shows_word_for_days():
	_reset()
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	var t: String = s.get_node("BoardText").text
	Story.apply_sets({"water_days_left": {"add": -1}})
	var t2: String = s.get_node("BoardText").text
	s.free()
	_reset()
	return t == "اثنا عشر" and t2 == "أحد عشر"


func test_village_state_moves_cart_after_decision():
	_reset()
	Story.apply_sets({"encouraged_basil": true})
	Story.current_beat = "what_changed"
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	s.get_node("VillageState").apply()
	var ok: bool = s.get_node("WaterCart").position.is_equal_approx(s.get_node("Markers/CartAside").position) and s.get_node("ToolOnDoor").visible
	s.free()
	_reset()
	return ok