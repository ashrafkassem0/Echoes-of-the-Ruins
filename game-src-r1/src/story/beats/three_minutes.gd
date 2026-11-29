extends Beat


func run() -> void:
	controls(true)
	node("Drip").visible = true
	enable("NotebookUse")
	await wait_for("notebook")
	enable("NotebookUse", false)
	var nb = node("NotebookPanel")
	nb.show_line("ch1.notebook.coupling.01")
	nb.start_counter()
	_light("PanelLine1", "P01")
	node("ValveUse").set_prompt("أدر الصمام")
	enable("ValveUse")
	await wait_for("valve")
	enable("ValveUse", false)
	await _turn_valve(-1.0)
	node("Drip").visible = false
	_dim("PanelLine1")
	var cu = node("CouplingUse")
	cu.enabled = true
	for step in ["فكّ", "بدّل", "شدّ"]:
		cu.set_prompt(step)
		await wait_for("coupling")
	cu.enabled = false
	node("Coupling/Mesh").material_override = load("res://assets/look/materials/copper.tres")
	_light("PanelLine2", "P02")
	node("ValveUse").set_prompt("افتح الصمام (E مطوّلاً)")
	enable("ValveUse")
	while true:
		await wait_for("valve")
		if await _hold_turn():
			break
		await _spray()
		_light("PanelLine2", "P02")
	enable("ValveUse", false)
	_fill_basin()
	_dim("PanelLine2")
	nb.stop_counter()
	await maha_scene()
	nb.close()
	enable("ToVillage")
	await wait_for("to_village")
	enable("ToVillage", false)
	finish()


func maha_scene() -> void:
	var maha = node("Maha")
	maha.hold(true)
	await say("maha_morning")
	node("Package").visible = true
	node("Coins").visible = true
	enable("PackageUse")
	await wait_for("package")
	enable("PackageUse", false)
	node("Package").visible = false
	Journal.add_item("ammar_package")
	node("Coins").visible = false
	var layan: Node3D = node("Layan")
	layan.visible = true
	layan.look_at(Vector3(node("Radio").global_position.x, layan.global_position.y, node("Radio").global_position.z), Vector3.UP)
	node("Letter").visible = true
	enable("LetterUse")
	await wait_for("letter")
	enable("LetterUse", false)
	node("Letter").visible = false
	Journal.add_item("layan_letter")
	maha.hold(false)


func _light(label_path: String, phrase_id: String) -> void:
	var l: Label3D = node(label_path)
	l.text = Phrases.text(phrase_id)
	l.modulate = Color.WHITE
	EventBus.phrase_heard.emit(phrase_id)


func _dim(label_path: String) -> void:
	(node(label_path) as Label3D).modulate = Color.DIM_GRAY


func _turn_valve(direction: float) -> void:
	var valve: Node3D = node("Valve")
	var need := float(Config.get_value("gameplay", "valve_turn_sec"))
	var t := 0.0
	while t < need:
		await get_tree().process_frame
		var d := get_process_delta_time()
		t += d
		valve.rotate_object_local(Vector3.UP, direction * d)


func _hold_turn() -> bool:
	var valve: Node3D = node("Valve")
	var need := float(Config.get_value("gameplay", "valve_turn_sec"))
	var held := 0.0
	while held < need:
		if not Input.is_action_pressed("interact"):
			return false
		await get_tree().process_frame
		var d := get_process_delta_time()
		held += d
		valve.rotate_object_local(Vector3.UP, d)
	return true


func _spray() -> void:
	var spray: Node3D = node("Spray")
	spray.visible = true
	var valve: Node3D = node("Valve")
	valve.rotation_degrees = Vector3(valve.rotation_degrees.x, 0.0, 0.0)
	await wait_key("valve_spray_sec")
	spray.visible = false


func _fill_basin() -> void:
	var water: Node3D = node("BasinWater")
	var full: Node3D = node("Markers/BasinFull")
	var tw := create_tween()
	tw.tween_property(water, "position", full.position, float(Config.get_value("gameplay", "valve_turn_sec")))