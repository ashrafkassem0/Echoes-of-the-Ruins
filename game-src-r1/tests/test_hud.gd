extends Node


func test_pips_match_player_health():
	var s: Node = load("res://scenes/test_arena.tscn").instantiate()
	add_child(s)
	var hud = s.get_node("Hud")
	hud._process(0.0)
	var full: bool = hud.pip_count() == 5
	s.get_node("Player/Health").take_damage(2)
	var after: bool = hud.pip_count() == 3
	s.free()
	return full and after