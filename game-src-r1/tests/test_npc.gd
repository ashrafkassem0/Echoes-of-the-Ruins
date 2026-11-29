extends Node


func _village() -> Node:
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	return s


func test_basil_placed_at_night_marker():
	GameState.set_time_slot("night")
	var s := _village()
	var basil: Node3D = s.get_node("Basil")
	var marker: Node3D = s.get_node("Markers/basil_workshop")
	var ok := basil.visible and basil.global_position.distance_to(marker.global_position) < 0.01
	s.free()
	return ok


func test_basil_targets_alley_in_morning():
	GameState.set_time_slot("night")
	var s := _village()
	GameState.set_time_slot("morning")
	var basil = s.get_node("Basil")
	var ok: bool = basil.target_marker == "basil_alley" and basil.current_state == "idle" and basil._walking
	s.free()
	GameState.set_time_slot("night")
	return ok


func test_ammar_hidden_by_day():
	GameState.set_time_slot("day")
	var s := _village()
	var ok: bool = not s.get_node("Ammar").visible
	s.free()
	GameState.set_time_slot("night")
	return ok


func test_hold_stops_schedule():
	GameState.set_time_slot("night")
	var s := _village()
	var basil = s.get_node("Basil")
	basil.hold(true)
	GameState.set_time_slot("morning")
	var ok: bool = basil.target_marker == "basil_workshop"
	s.free()
	GameState.set_time_slot("night")
	return ok