extends Node


func _make() -> Node:
	var gu: Node = load("res://src/enemies/guard_unit.tscn").instantiate()
	gu.active = false
	add_child(gu)
	return gu


func test_idle_to_detect():
	var gu := _make()
	gu.tick(0.1, Vector3(0, 0, -6))
	var ok: bool = gu.state == "detect"
	gu.free()
	return ok


func test_detect_to_telegraph_shows_line():
	var gu := _make()
	gu.enter("detect")
	gu.tick(0.1, Vector3(0, 0, -1.5))
	var ok: bool = gu.state == "telegraph" and gu.get_node("TelegraphLine").visible
	gu.free()
	return ok


func test_telegraph_then_recovery_then_detect():
	var gu := _make()
	gu.enter("telegraph")
	gu.tick(1.0, Vector3(0, 0, -1.5))
	var after_strike: bool = gu.state == "recovery" and not gu.get_node("TelegraphLine").visible
	gu.tick(1.3, Vector3(0, 0, -1.5))
	var ok: bool = after_strike and gu.state == "detect"
	gu.free()
	return ok


func test_far_player_returns_idle():
	var gu := _make()
	gu.enter("detect")
	gu.tick(0.1, Vector3(0, 0, -20))
	var ok: bool = gu.state == "idle"
	gu.free()
	return ok