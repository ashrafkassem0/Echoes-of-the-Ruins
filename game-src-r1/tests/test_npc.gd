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


func test_maha_lies_on_the_bed_at_night():
	GameState.set_time_slot("night")
	var s: Node = load("res://scenes/home.tscn").instantiate()
	add_child(s)
	var maha: CharacterBody3D = s.get_node("Maha")
	var model: Node3D = maha.get_node("Model")
	var along: Vector3 = model.global_basis.y
	var face: Vector3 = model.global_basis.z
	var mid := model.global_position + along * 0.84
	var bed: Node3D = s.get_node("MahaBed")
	var lying: bool = absf(along.y) < 0.05 and absf(along.x) > 0.95 and face.y > 0.95
	var on_bed: bool = Vector2(mid.x, mid.z).distance_to(Vector2(bed.global_position.x, bed.global_position.z)) < 0.2
	var on_mattress: bool = mid.y > 0.6 and mid.y < 1.15
	var shape := maha.get_node("Shape") as CollisionShape3D
	var clear: bool = shape.disabled
	GameState.set_time_slot("morning")
	var stood: bool = absf(model.global_basis.y.y) > 0.95 and not shape.disabled
	s.free()
	GameState.set_time_slot("night")
	return lying and on_bed and on_mattress and clear and stood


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