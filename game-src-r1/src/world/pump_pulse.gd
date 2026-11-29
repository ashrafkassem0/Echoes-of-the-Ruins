extends AudioStreamPlayer3D

signal pulse_emitted
signal pulse_skipped

var state: String = "beating"
var _beat_count := 0
var _skip_pending := false


func _ready() -> void:
	max_distance = Config.get_value("world", "pump_pulse_max_distance")
	var path = Config.get_value("world", "pump_pulse_sample_path")
	if path != null and ResourceLoader.exists(path):
		stream = load(path)
	var timer := Timer.new()
	timer.wait_time = Config.get_value("world", "pump_pulse_interval_sec")
	timer.timeout.connect(_on_beat)
	add_child(timer)
	timer.start()
	EventBus.pump_state_changed.connect(set_state)
	set_state(GameState.pump_state)


func set_state(new_state: String) -> void:
	var states: Array = Config.get_value("world", "pump_states")
	if not states.has(new_state):
		push_error("pump_pulse: unknown state " + new_state)
		return
	state = new_state
	_skip_pending = new_state == "skip_one"
	_beat_count = 0


func _on_beat() -> void:
	_beat_count += 1
	var sound := true
	if state == "silent":
		sound = false
	elif state == "skip_one" and _skip_pending:
		sound = false
		_skip_pending = false
		state = "beating"
	elif state == "limping" and _beat_count % int(Config.get_value("world", "pump_limp_every_n")) == 0:
		sound = false
	if sound:
		pulse_emitted.emit()
		$Indicator.visible = not $Indicator.visible
		if stream != null:
			play()
	else:
		pulse_skipped.emit()