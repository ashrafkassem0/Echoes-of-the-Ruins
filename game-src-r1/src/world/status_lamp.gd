extends Node3D

signal state_changed(state: String)

@export var lamp_id: String = ""

var state: String = "off"
var _blink_on := false
var _mats: Dictionary = {}


func _ready() -> void:
	add_to_group("status_lamp")
	var energy: float = Config.get_value("look", "lamp_emission_energy")
	for m in ["lamp_off", "lamp_red", "lamp_amber"]:
		var mat: StandardMaterial3D = load("res://assets/look/materials/%s.tres" % m).duplicate()
		if mat.emission_enabled:
			mat.emission_energy_multiplier = energy
		_mats[m] = mat
	$Light.light_energy = Config.get_value("look", "lamp_light_energy")
	$Light.shadow_enabled = false
	$Blink.wait_time = Config.get_value("look", "lamp_blink_sec")
	$Blink.timeout.connect(_on_blink)
	var hum = Config.get_value("voice", "lamp_hum_sample_path")
	if hum != null and ResourceLoader.exists(hum):
		$Hum.stream = load(hum)
	EventBus.lamp_state_requested.connect(_on_requested)
	set_state("off")


func _on_requested(target_id: String, new_state: String) -> void:
	if target_id == "" or target_id == lamp_id:
		set_state(new_state)


func set_state(new_state: String) -> bool:
	var states: Array = Config.get_value("look", "lamp_states")
	if not states.has(new_state):
		push_error("status_lamp: unknown state " + new_state)
		return false
	state = new_state
	$Blink.stop()
	$Hum.stop()
	_blink_on = true
	if new_state == "off":
		_show("lamp_off", false)
	elif new_state == "steady_red":
		_show("lamp_red", true)
	elif new_state == "pulse_red":
		_show("lamp_red", true)
		$Blink.start()
	elif new_state == "amber_hum":
		_show("lamp_amber", true)
		$Blink.start()
		if $Hum.stream != null:
			$Hum.play()
	state_changed.emit(new_state)
	return true


func flash() -> void:
	set_state("steady_red")
	get_tree().create_timer(Config.get_value("look", "lamp_blink_sec")).timeout.connect(func(): set_state("off"))


func _show(mat_name: String, lit: bool) -> void:
	$Bulb.material_override = _mats[mat_name]
	$Light.visible = lit
	if mat_name == "lamp_red":
		$Light.light_color = Color("#FF3B30")
	elif mat_name == "lamp_amber":
		$Light.light_color = Color("#FFB02E")


func _on_blink() -> void:
	_blink_on = not _blink_on
	var lit_mat := "lamp_amber" if state == "amber_hum" else "lamp_red"
	_show(lit_mat if _blink_on else "lamp_off", _blink_on)