extends Node


func test_half_water_is_midway():
	QuestState.reset()
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	QuestState.set_flag("water_days_left", 6)
	var y: float = s.get_node("CanalWater").target_y()
	s.free()
	QuestState.reset()
	return is_equal_approx(y, -1.55) if is_equal_approx(y, -1.55) else "expected -1.55 got %s" % y


func test_full_at_start():
	QuestState.reset()
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	var y: float = s.get_node("CanalWater").global_position.y
	s.free()
	return is_equal_approx(y, -0.3)