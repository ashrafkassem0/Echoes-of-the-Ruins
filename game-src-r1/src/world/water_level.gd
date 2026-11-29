extends Node3D

@export var full_marker_path: NodePath = ^"../Markers/WaterFull"
@export var empty_marker_path: NodePath = ^"../Markers/WaterEmpty"

var _tween: Tween


func _ready() -> void:
	QuestState.flag_changed.connect(_on_flag_changed)
	global_position.y = target_y()


func target_y() -> float:
	var start := float(Config.get_value("world", "water_days_start"))
	var left := float(QuestState.get_flag("water_days_left"))
	var ratio := clampf(left / start, 0.0, 1.0)
	var full: Node3D = get_node(full_marker_path)
	var empty: Node3D = get_node(empty_marker_path)
	return lerpf(empty.global_position.y, full.global_position.y, ratio)


func _on_flag_changed(flag_name: String, _value) -> void:
	if flag_name != "water_days_left":
		return
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "global_position:y", target_y(), Config.get_value("world", "water_level_tween_sec"))