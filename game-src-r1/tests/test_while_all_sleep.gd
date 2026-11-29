extends Node


func test_end_card_title():
	var c: Node = load("res://src/ui/end_card.tscn").instantiate()
	var ok: bool = c.get_node("Back/Title").text == "أصداء الخراب — 1: الجسر الذي توقف"
	c.free()
	return ok


func test_layan_line():
	var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue/ch1/layan_night.json"))
	return d["nodes"]["a"]["text_ar"] == "لم أقرأه. نظرتُ إليه فقط. لوقت طويل."


func test_home_has_last_beat():
	var s: Node = load("res://scenes/home.tscn").instantiate()
	var ok: bool = s.has_node("BeatWhileAllSleep") and s.has_node("WindowCamera") and s.has_node("FarCaravan")
	s.free()
	return ok