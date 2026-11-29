extends Beat


func run() -> void:
	controls(true)
	var gu = node("GuardUnit")
	gu.warning_text = Phrases.text("P10")
	gu.warning_phrase_id = "P10"
	gu.get_node("Warning").text = gu.warning_text
	gu.active = true
	node("Hud").visible = true
	Voice.active_lamp_id = "local_unit"
	EventBus.command_recognized.connect(_on_command)
	player().get_node("Health").died.connect(_on_player_died)
	await gu.defeated
	EventBus.command_recognized.disconnect(_on_command)
	node("Hud").visible = false
	enable("HandUse")
	await wait_for("hand")
	enable("HandUse", false)
	var hand: Node3D = node("PushHand")
	var tw := create_tween()
	tw.tween_property(hand, "rotation_degrees", Vector3(hand.rotation_degrees.x, hand.rotation_degrees.y, float(Config.get_value("gameplay", "hand_push_deg"))), float(Config.get_value("gameplay", "hand_push_sec")))
	await tw.finished
	finish()


func _on_command(command_id: String) -> void:
	if command_id == "red_pulse":
		EventBus.phrase_heard.emit("ch1.nader.redpulse.02")


func _on_player_died() -> void:
	if EventBus.command_recognized.is_connected(_on_command):
		EventBus.command_recognized.disconnect(_on_command)
	await wait_key("defeat_parts_lifetime_sec")
	SceneRouter.go("bridge", "FarBankSpawn")