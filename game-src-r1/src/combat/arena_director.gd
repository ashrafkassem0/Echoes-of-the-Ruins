extends Node


func _ready() -> void:
	_hook.call_deferred()


func _hook() -> void:
	for e in get_tree().get_nodes_in_group("enemy"):
		e.defeated.connect(_restart_later)
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_node("Health"):
		player.get_node("Health").died.connect(_restart_later)


func _restart_later() -> void:
	await get_tree().create_timer(Config.get_value("gameplay", "defeat_parts_lifetime_sec")).timeout
	get_tree().reload_current_scene()