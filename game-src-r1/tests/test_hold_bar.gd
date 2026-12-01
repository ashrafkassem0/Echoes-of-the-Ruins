extends Node


func test_bar_fills_and_closes():
	var bar = load("res://src/ui/hold_bar.tscn").instantiate()
	add_child(bar)
	bar.begin("فكّ الوصلة")
	bar.set_ratio(0.4)
	var shown: bool = bar.visible and bar.get_node("Panel/Box/Step").text == "فكّ الوصلة" and is_equal_approx(bar.get_node("Panel/Box/Bar").value, 0.4)
	bar.set_ratio(1.0)
	var full: bool = is_equal_approx(bar.get_node("Panel/Box/Bar").value, 1.0)
	bar.close()
	var hidden: bool = not bar.visible
	bar.free()
	return shown and full and hidden


func test_coupling_times_come_from_config():
	var sec := float(Config.get_value("gameplay", "coupling_step_sec"))
	var spin := float(Config.get_value("gameplay", "coupling_spin"))
	var shift := float(Config.get_value("gameplay", "coupling_shift"))
	return sec > 1.0 and spin > 0.0 and shift > 0.0
