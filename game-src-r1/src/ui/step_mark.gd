extends Node3D

var _target: Node3D = null
var _t := 0.0


func _ready() -> void:
	var theme := ThemeDB.get_project_theme()
	if theme != null and theme.default_font != null:
		$Caption.font = theme.default_font
		$Arrow.font = theme.default_font
	visible = false
	$Banner/Panel.visible = false


func show_step(target: Node3D, text: String) -> void:
	_target = target
	$Caption.text = text
	$Banner/Panel/Step.text = text
	visible = true
	$Banner/Panel.visible = true
	_place()


func hide_step() -> void:
	visible = false
	$Banner/Panel.visible = false
	_target = null


func _process(delta: float) -> void:
	if _target == null:
		return
	_t += delta
	_place()


func _place() -> void:
	var bob := sin(_t) * float(Config.get_value("gameplay", "step_mark_bob"))
	global_position = _target.global_position + _offset() + Vector3.UP * bob


func _offset() -> Vector3:
	var off: Array = Config.get_value("gameplay", "step_mark_offset")
	return Vector3(float(off[0]), float(off[1]), float(off[off.size() - 1]))
