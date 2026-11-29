extends Beat

var _done := false


func run() -> void:
	controls(true)
	Voice.active_lamp_id = "local_unit"
	enable("CableUseW")
	await wait_for("cable_w")
	enable("CableUseW", false)
	await ride_cable("CableStart", "CableEnd")
	enable("LocalUnitZone")
	await wait_for("local_unit_zone")
	enable("LocalUnitZone", false)
	await say("unit_ready")
	enable("ManualUse")
	await wait_for("manual")
	enable("ManualUse", false)
	await say("manual")
	EventBus.lamp_state_requested.emit("local_unit", "amber_hum")
	await say("first_try")
	EventBus.lamp_state_requested.emit("local_unit", "off")
	node("UnitHint").visible = true
	EventBus.voice_outcome.connect(_on_outcome)
	while true:
		var cmd: String = await EventBus.command_recognized
		if cmd == "red_pulse":
			break
	_done = true
	EventBus.voice_outcome.disconnect(_on_outcome)
	node("UnitHint").visible = false
	var tw := create_tween()
	tw.tween_property(node("Plunger"), "position", node("Markers/PlungerIn").position, float(Config.get_value("gameplay", "cable_car_sec")))
	await tw.finished
	EventBus.pump_state_changed.emit("limping" if QuestState.get_flag("bridge_method") == "shortcut" else "beating")
	await say("pump_on")
	finish()


func _on_outcome(outcome: String, _text: String) -> void:
	if outcome == "unmatched" and not _done and not Dialogue.active:
		Dialogue.start("not_clear")