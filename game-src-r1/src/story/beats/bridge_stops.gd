extends Beat


func run() -> void:
	controls(false)
	var arms = node("BridgeArms")
	var lift := float(Config.get_value("gameplay", "bridge_lift_deg"))
	var frozen := float(Config.get_value("gameplay", "bridge_frozen_deg"))
	var sec := float(Config.get_value("gameplay", "bridge_move_sec")) * frozen / lift
	arms.set_angle(0.0)
	await arms.move_to(frozen, sec)
	Story.apply_sets({"bridge_stopped": true})
	EventBus.pump_state_changed.emit("silent")
	await say("bridge_stops")
	controls(true)
	enable("BoxUse")
	await wait_for("box")
	enable("BoxUse", false)
	await say("box_ask")
	finish()