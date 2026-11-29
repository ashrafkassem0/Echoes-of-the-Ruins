extends Node


func test_arena_builds():
	var scene: Node = load("res://scenes/test_arena.tscn").instantiate()
	var ok: bool = scene.has_node("Sun") and scene.has_node("WorldEnvironment") and scene.has_node("Markers/PlayerSpawn") and scene.has_node("Floor/Shape")
	scene.free()
	return ok if ok else "test_arena is missing Sun, WorldEnvironment, Markers/PlayerSpawn or Floor/Shape"