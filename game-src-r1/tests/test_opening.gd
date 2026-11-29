extends Node


func test_home_has_opening_beat():
	var s: Node = load("res://scenes/home.tscn").instantiate()
	var b = s.get_node_or_null("BeatOpening")
	var ok: bool = b != null and b.beat_id == "opening"
	s.free()
	return ok


func test_opening_dialogue_uses_phrase_text():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/ch1/opening.json"))
	return data["nodes"]["father"]["text"] == Phrases.text("ch1.father.opening.01")


func test_main_menu_loads():
	var m: Node = load("res://src/ui/main_menu.tscn").instantiate()
	var ok: bool = m.has_node("Box/Start") and m.has_node("Box/Continue")
	m.free()
	return ok