extends Node


func _make() -> Node:
	var gu: Node = load("res://src/enemies/guard_unit.tscn").instantiate()
	gu.active = false
	add_child(gu)
	var target := Node3D.new()
	add_child(target)
	target.global_position = Vector3(0, 0, -3)
	gu._target = target
	return gu


func test_red_pulse_freezes_then_recovers():
	var gu := _make()
	gu.enter("detect")
	EventBus.command_recognized.emit("red_pulse")
	var frozen: bool = gu.state == "frozen"
	gu.tick(1.0, Vector3(0, 0, -3))
	var still: bool = gu.state == "frozen"
	gu.tick(1.1, Vector3(0, 0, -3))
	var ok: bool = frozen and still and gu.state == "recovery"
	gu._target.free()
	gu.free()
	return ok


func test_other_command_ignored():
	var gu := _make()
	gu.enter("detect")
	EventBus.command_recognized.emit("green_restrain")
	var ok: bool = gu.state == "detect"
	gu._target.free()
	gu.free()
	return ok


func test_defeat_breaks_into_parts():
	var gu := _make()
	var got := [false]
	gu.defeated.connect(func(): got[0] = true)
	gu.get_node("Health").take_damage(3)
	var ok: bool = gu.state == "defeat" and gu.get_node("Parts").get_child_count() == 0 and got[0]
	gu._target.free()
	return ok