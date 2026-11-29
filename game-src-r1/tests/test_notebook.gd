extends Node


func test_estimate_struck_after_overrun():
	var nb: Node = load("res://src/ui/notebook_panel.tscn").instantiate()
	add_child(nb)
	nb.show_line("ch1.notebook.coupling.01")
	nb.start_counter()
	var est := float(Config.get_value("gameplay", "estimate_minutes_coupling"))
	var per := float(Config.get_value("gameplay", "notebook_minutes_per_real_sec"))
	nb._process((est + 1.0) / per)
	var ok: bool = nb.estimate.text.contains("[s]") and nb.minutes > est
	nb.free()
	return ok


func test_counter_stops():
	var nb: Node = load("res://src/ui/notebook_panel.tscn").instantiate()
	add_child(nb)
	nb.show_line("ch1.notebook.coupling.01")
	nb.start_counter()
	nb.stop_counter()
	nb._process(1.0)
	var ok: bool = nb.minutes == 0.0
	nb.free()
	return ok


func test_home_has_three_minutes_beat():
	var s: Node = load("res://scenes/home.tscn").instantiate()
	var ok: bool = s.has_node("BeatThreeMinutes") and s.has_node("NotebookPanel")
	s.free()
	return ok