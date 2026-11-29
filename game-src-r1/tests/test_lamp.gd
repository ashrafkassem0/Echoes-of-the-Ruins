extends Node


func _make() -> Node:
	var l: Node = load("res://src/world/status_lamp.tscn").instantiate()
	l.lamp_id = "t"
	add_child(l)
	return l


func test_four_states():
	var l := _make()
	var ok := true
	for s in ["off", "steady_red", "pulse_red", "amber_hum"]:
		ok = ok and l.set_state(s) and l.state == s
	ok = ok and l.set_state("off") and not l.get_node("Light").visible
	ok = ok and l.set_state("steady_red") and l.get_node("Light").visible
	l.free()
	return ok


func test_unknown_state_rejected():
	var l := _make()
	var ok: bool = not l.set_state("green")
	l.free()
	return ok


func test_bus_targets_by_id():
	var l := _make()
	EventBus.lamp_state_requested.emit("other", "steady_red")
	var ignored: bool = l.state == "off"
	EventBus.lamp_state_requested.emit("t", "amber_hum")
	var taken: bool = l.state == "amber_hum"
	l.free()
	return ignored and taken