extends Beat


func run() -> void:
	controls(false)
	node("Bundle").visible = true
	var maha = node("Maha")
	maha.hold(true)
	maha.global_position = node("Markers/maha_kitchen").global_position
	maha.visible = true
	node("Coins").visible = true
	node("Layan").visible = true
	await wait_key("shot_sec")
	Dialogue.start("layan_night")
	await wait_key("shot_sec")
	if Dialogue.active:
		Dialogue.advance()
	node("FarArm_A").rotation_degrees = Vector3.ZERO
	node("FarArm_B").rotation_degrees = Vector3.ZERO
	node("FarCaravan").visible = true
	node("WindowCamera").current = true
	await wait_key("shot_sec")
	add_child(load("res://src/ui/end_card.tscn").instantiate())
	await wait_key("shot_sec")
	maha.hold(false)
	finish()
	get_tree().change_scene_to_file("res://src/ui/main_menu.tscn")