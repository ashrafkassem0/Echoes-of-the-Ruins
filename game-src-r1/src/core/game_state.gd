extends Node

signal time_slot_changed(slot: String)

var time_slot: String = ""
var pump_state: String = "beating"


func _ready() -> void:
	time_slot = _slots()[0]
	EventBus.pump_state_changed.connect(func(state): pump_state = state)


func set_time_slot(slot: String) -> bool:
	if not _slots().has(slot):
		push_error("GameState: unknown slot " + slot)
		return false
	time_slot = slot
	time_slot_changed.emit(slot)
	return true


func next_slot() -> void:
	var slots := _slots()
	var i := slots.find(time_slot) + 1
	if i >= slots.size():
		i = 0
	set_time_slot(slots[i])


func _slots() -> Array:
	return Config.get_value("world", "time_slots")