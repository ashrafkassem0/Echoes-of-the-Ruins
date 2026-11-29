extends Node

var _attack_ready := true
var _dodge_ready := true

@onready var player: CharacterBody3D = get_parent()
@onready var hitbox: Area3D = get_parent().get_node("SwordHitbox")
@onready var health: Node = get_parent().get_node("Health")


func _ready() -> void:
	health.died.connect(func(): player.controls_enabled = false)


func _unhandled_input(event: InputEvent) -> void:
	if not player.controls_enabled:
		return
	if event.is_action_pressed("attack") and _attack_ready:
		attack()
	elif event.is_action_pressed("dodge") and _dodge_ready:
		dodge()


func attack() -> void:
	_attack_ready = false
	var blade: Node3D = hitbox.get_node("Blade")
	blade.visible = true
	for b in hitbox.get_overlapping_bodies():
		if b.is_in_group("enemy") and b.has_node("Health"):
			b.get_node("Health").take_damage(int(Config.get_value("gameplay", "sword_damage")))
	await get_tree().create_timer(Config.get_value("gameplay", "attack_active_sec")).timeout
	blade.visible = false
	await get_tree().create_timer(Config.get_value("gameplay", "attack_cooldown_sec")).timeout
	_attack_ready = true


func dodge() -> void:
	_dodge_ready = false
	var duration := float(Config.get_value("gameplay", "dodge_duration_sec"))
	var forward := -player.global_transform.basis.z
	player.external_velocity = forward * (float(Config.get_value("gameplay", "dodge_distance")) / duration)
	player.dodge_lock = true
	health.invulnerable = true
	await get_tree().create_timer(duration).timeout
	player.dodge_lock = false
	health.invulnerable = false
	await get_tree().create_timer(Config.get_value("gameplay", "dodge_cooldown_sec")).timeout
	_dodge_ready = true