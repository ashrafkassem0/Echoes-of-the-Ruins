extends Node


func _make() -> Node:
	var h: Node = load("res://src/combat/health.gd").new()
	h.max_health_key = "player_max_health"
	add_child(h)
	return h


func test_starts_full():
	var h := _make()
	var ok: bool = h.current == 5 and h.max_health == 5
	h.free()
	return ok


func test_dies_at_zero_once():
	var h := _make()
	var deaths := [0]
	h.died.connect(func(): deaths[0] += 1)
	h.take_damage(3)
	h.take_damage(3)
	h.take_damage(3)
	var ok: bool = h.current == 0 and deaths[0] == 1
	h.free()
	return ok


func test_invulnerable_ignores_damage():
	var h := _make()
	h.invulnerable = true
	h.take_damage(2)
	var ok: bool = h.current == 5
	h.free()
	return ok


func test_player_has_combat_nodes():
	var p: Node = load("res://src/player/player.tscn").instantiate()
	var ok: bool = p.has_node("Health") and p.has_node("SwordHitbox/Blade") and p.has_node("Combat")
	p.free()
	return ok