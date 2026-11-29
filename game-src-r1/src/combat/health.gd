extends Node

signal damaged(amount: int, current: int)
signal died

@export var max_health_key: String = ""

var max_health := 1
var current := 1
var invulnerable := false


func _ready() -> void:
	if max_health_key != "":
		max_health = int(Config.get_value("gameplay", max_health_key))
	current = max_health


func take_damage(amount: int) -> void:
	if invulnerable or current <= 0:
		return
	current = maxi(0, current - amount)
	damaged.emit(amount, current)
	if current == 0:
		died.emit()


func reset() -> void:
	current = max_health