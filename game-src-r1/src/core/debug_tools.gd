extends Node

var _pump_index := 0
var _lamp_index := 0
var _label: Label


func _ready() -> void:
	if not OS.is_debug_build():
		set_process_input(false)
		set_process(false)
		return
	var layer := CanvasLayer.new()
	layer.layer = Config.get_value("look", "debug_layer")
	add_child(layer)
	_label = Label.new()
	layer.add_child(_label)


func _process(_delta: float) -> void:
	_label.text = "slot: %s | water: %s | pump: %s | lamp: %s" % [GameState.time_slot, str(QuestState.get_flag("water_days_left")), _current("world", "pump_states", _pump_index), _current("look", "lamp_states", _lamp_index)]


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_next_slot"):
		GameState.next_slot()
	elif event.is_action_pressed("debug_reload_look"):
		Config.reload()
		EventBus.look_reload_requested.emit()
	elif event.is_action_pressed("debug_water_minus"):
		var left := int(QuestState.get_flag("water_days_left"))
		QuestState.set_flag("water_days_left", maxi(0, left - 1))
	elif event.is_action_pressed("debug_pump_toggle"):
		_pump_index = _next_index("world", "pump_states", _pump_index)
		EventBus.pump_state_changed.emit(_current("world", "pump_states", _pump_index))
	elif event.is_action_pressed("debug_lamp_cycle"):
		_lamp_index = _next_index("look", "lamp_states", _lamp_index)
		EventBus.lamp_state_requested.emit("", _current("look", "lamp_states", _lamp_index))
	elif event.is_action_pressed("debug_perf_probe"):
		var probe := get_node_or_null("/root/PerfProbe")
		if probe != null:
			probe.start()
	elif event.is_action_pressed("debug_next_beat"):
		var story := get_node_or_null("/root/Story")
		if story != null:
			story.debug_next_beat()


func _next_index(file: String, key: String, index: int) -> int:
	var list: Array = Config.get_value(file, key)
	return (index + 1) % list.size()


func _current(file: String, key: String, index: int) -> String:
	var list: Array = Config.get_value(file, key)
	return list[index]