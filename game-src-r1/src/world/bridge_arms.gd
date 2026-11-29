extends Node

var angle := 0.0


func set_angle(deg: float) -> void:
	angle = deg
	get_parent().get_node("ArmPivot_A").rotation_degrees.z = deg
	get_parent().get_node("ArmPivot_B").rotation_degrees.z = -deg


func move_to(deg: float, sec: float) -> void:
	var tw := create_tween()
	tw.tween_method(set_angle, angle, deg, sec)
	await tw.finished