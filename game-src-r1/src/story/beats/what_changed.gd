extends Beat


func run() -> void:
	controls(false)
	await node("BridgeArms").move_to(0.0, float(Config.get_value("gameplay", "bridge_move_sec")))
	var tw := create_tween()
	tw.tween_property(node("VillageCaravan"), "position", node("Markers/CaravanNear").position, float(Config.get_value("gameplay", "caravan_cross_sec")))
	await tw.finished
	controls(true)
	node("BasilTalk").used.connect(func(): Dialogue.start("basil_worked"))
	node("BasilTalk").enabled = QuestState.get_flag("encouraged_basil")
	node("AmmarTalk").used.connect(func(): Dialogue.start("ammar_evening"))
	enable("AmmarTalk")
	node("SalmaTalk").used.connect(_nod)
	enable("SalmaTalk")
	enable("ToHome")
	await wait_for("to_home")
	for n in ["BasilTalk", "AmmarTalk", "SalmaTalk", "ToHome"]:
		enable(n, false)
	finish()


func _nod() -> void:
	var s: Node3D = node("SalmaVillage")
	var sec := float(Config.get_value("gameplay", "nod_sec"))
	var tw := create_tween()
	tw.tween_property(s, "rotation_degrees:x", float(Config.get_value("gameplay", "nod_deg")), sec)
	tw.tween_property(s, "rotation_degrees:x", 0.0, sec)