class_name Beat
extends Node

@export var beat_id: String = ""

var _ran := false


func _ready() -> void:
	EventBus.beat_started.connect(_on_beat_started)
	if beat_id != "" and Story.current_beat == beat_id:
		_begin.call_deferred()


func _on_beat_started(id: String) -> void:
	if id == beat_id:
		_begin()


func _begin() -> void:
	if _ran:
		return
	_ran = true
	run()


func run() -> void:
	pass


func finish() -> void:
	Story.advance()


func scene_root() -> Node:
	return get_parent()


func node(path: String) -> Node:
	return scene_root().get_node(path)


func enable(path: String, on: bool = true) -> void:
	node(path).enabled = on


func wait_for(id: String) -> void:
	while true:
		var got: String = await EventBus.interacted
		if got == id:
			return


func say(dialogue_id: String) -> void:
	if Dialogue.start(dialogue_id):
		await Dialogue.finished


func wait_key(gameplay_key: String) -> void:
	await get_tree().create_timer(float(Config.get_value("gameplay", gameplay_key))).timeout


func player() -> Node:
	return get_tree().get_first_node_in_group("player")


func controls(on: bool) -> void:
	var p = player()
	if p != null:
		p.controls_enabled = on


func ride_cable(from_marker: String, to_marker: String) -> void:
	var p: Node3D = player()
	var car: Node3D = node("CableCar")
	var a: Vector3 = node("Markers/" + from_marker).global_position
	var b: Vector3 = node("Markers/" + to_marker).global_position
	var lift := Vector3.UP * (car.global_position.y - a.y)
	controls(false)
	p.set_physics_process(false)
	p.global_position = a
	car.global_position = a + lift
	var sec := float(Config.get_value("gameplay", "cable_car_sec"))
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "global_position", b, sec)
	tw.tween_property(car, "global_position", b + lift, sec)
	await tw.finished
	p.set_physics_process(true)
	controls(true)