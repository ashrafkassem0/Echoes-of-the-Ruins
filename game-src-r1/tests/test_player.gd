extends Node


func test_player_joins_group():
	var p: Node = load("res://src/player/player.tscn").instantiate()
	add_child(p)
	var ok: bool = p.is_in_group("player") and p.controls_enabled
	p.free()
	return ok if ok else "player not in group or controls disabled"


func test_arena_has_player():
	var scene: Node = load("res://scenes/test_arena.tscn").instantiate()
	var ok: bool = scene.has_node("Player/Listener")
	scene.free()
	return ok if ok else "test_arena has no Player/Listener"