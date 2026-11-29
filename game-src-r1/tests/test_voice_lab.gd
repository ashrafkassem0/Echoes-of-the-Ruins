extends Node


func test_lab_sets_lamp_and_renders():
	var s: Node = load("res://scenes/voice_lab.tscn").instantiate()
	add_child(s)
	var ok: bool = Voice.active_lamp_id == "lab" and s.has_node("LabLamp") and s.has_node("LabUI")
	s.free()
	Voice.active_lamp_id = ""
	return ok