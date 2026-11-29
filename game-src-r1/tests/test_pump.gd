extends Node


func _make() -> Node:
	var p: Node = load("res://src/world/pump_pulse.tscn").instantiate()
	add_child(p)
	return p


func _run(p: Node, beats: int) -> Array:
	var counts := [0, 0]
	p.pulse_emitted.connect(func(): counts[0] += 1)
	p.pulse_skipped.connect(func(): counts[1] += 1)
	for i in beats:
		p._on_beat()
	return counts


func test_silent():
	var p := _make()
	p.set_state("silent")
	var c := _run(p, 3)
	p.free()
	return c == [0, 3]


func test_skip_one_then_beats():
	var p := _make()
	p.set_state("skip_one")
	var c := _run(p, 3)
	var back: bool = p.state == "beating"
	p.free()
	return c == [2, 1] and back


func test_limping_every_third():
	var p := _make()
	p.set_state("limping")
	var c := _run(p, 6)
	p.free()
	return c == [4, 2]


func test_unknown_state_ignored():
	var p := _make()
	p.set_state("dancing")
	var ok: bool = p.state != "dancing"
	p.free()
	return ok