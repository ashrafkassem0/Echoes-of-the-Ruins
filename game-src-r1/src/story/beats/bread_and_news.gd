extends Beat


func run() -> void:
	controls(true)
	var board = node("BoardUse")
	board.used.connect(func(): node("BoardText").visible = true)
	board.enabled = true
	enable("BasilUse")
	await wait_for("basil")
	enable("BasilUse", false)
	await say("basil_try")
	if QuestState.get_flag("encouraged_basil"):
		node("ToolOnCart").visible = true
		var tw := create_tween()
		tw.tween_property(node("WaterCart"), "position", node("Markers/CartAside").position, float(Config.get_value("gameplay", "cart_move_sec")))
		await tw.finished
		node("ToolOnCart").visible = false
		node("ToolOnDoor").visible = true
	else:
		node("ToolInScrap").visible = true
	var from: Vector3 = node("Markers/basil_alley").global_position
	var far := float(Config.get_value("gameplay", "leave_distance"))
	while player().global_position.distance_to(from) < far:
		await get_tree().process_frame
	EventBus.pump_state_changed.emit("skip_one")
	enable("ToSquare")
	await wait_for("to_square")
	enable("ToSquare", false)
	board.enabled = false
	finish()