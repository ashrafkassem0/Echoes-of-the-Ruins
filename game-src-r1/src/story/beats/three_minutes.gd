extends Beat

var _bar: Node = null
var _mark: Node = null
var _coupling_rest := Vector3.ZERO


func run() -> void:
	controls(true)
	node("Drip").visible = true
	_guide("NotebookUse", "غرفتك — افتح الدفتر")
	enable("NotebookUse")
	await wait_for("notebook")
	enable("NotebookUse", false)
	var nb = node("NotebookPanel")
	nb.show_line("ch1.notebook.coupling.01")
	nb.start_counter()
	_light("PanelLine1", "P01")
	node("ValveUse").set_prompt("أدر الصمام")
	_guide("ValveUse", "غرفة مها — أغلق الصمام")
	enable("ValveUse")
	await wait_for("valve")
	enable("ValveUse", false)
	await _turn_valve(-1.0)
	node("Drip").visible = false
	_dim("PanelLine1")
	var cu = node("CouplingUse")
	cu.enabled = true
	_coupling_rest = node("Coupling").position
	_guide("CouplingUse", "غرفة مها — اضغط E لفكّ الوصلة")
	await _repair_step("فكّ الوصلة", 1.0, 0.0, 1.0)
	_guide("CouplingUse", "غرفة مها — اضغط E لتبديل الوصلة")
	await _repair_step("بدّل الوصلة", 1.0, 1.0, 1.0)
	_guide("CouplingUse", "غرفة مها — اضغط E لشدّ الوصلة")
	await _repair_step("شدّ الوصلة", -1.0, 1.0, 0.0)
	cu.enabled = false
	node("Coupling/Mesh").material_override = load("res://assets/look/materials/copper.tres")
	_light("PanelLine2", "P02")
	node("ValveUse").set_prompt("افتح الصمام (E مطوّلاً)")
	_guide("ValveUse", "غرفة مها — افتح الصمام ببطء")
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
	_guide("ToVillage", "الباب — إلى القرية")
	enable("ToVillage")
	await wait_for("to_village")
	enable("ToVillage", false)
	_clear_guide()
	finish()


func maha_scene() -> void:
	var maha = node("Maha")
	maha.hold(true)
	_guide("Maha", "غرفة المعيشة — مها")
	await say("maha_morning")
	node("Package").visible = true
	node("Coins").visible = true
	_guide("Package", "غرفة المعيشة — الطرد")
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
	_guide("Letter", "غرفة المعيشة — الرسالة")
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
	var bar := _ensure_bar()
	bar.begin("أدر الصمام")
	var need := float(Config.get_value("gameplay", "valve_turn_sec"))
	var t := 0.0
	while t < need:
		await get_tree().process_frame
		var d := get_process_delta_time()
		t += d
		bar.set_ratio(t / need)
		valve.rotate_object_local(Vector3.UP, direction * d)
	bar.close()


func _hold_turn() -> bool:
	var valve: Node3D = node("Valve")
	var bar := _ensure_bar()
	bar.begin("ثبّت E · افتح الصمام")
	var need := float(Config.get_value("gameplay", "valve_turn_sec"))
	var held := 0.0
	while held < need:
		if not Input.is_action_pressed("interact"):
			bar.close()
			return false
		await get_tree().process_frame
		var d := get_process_delta_time()
		held += d
		bar.set_ratio(held / need)
		valve.rotate_object_local(Vector3.UP, d)
	bar.close()
	return true


func _repair_step(label: String, spin_sign: float, from_h: float, to_h: float) -> void:
	var coupling: Node3D = node("Coupling")
	var shift := float(Config.get_value("gameplay", "coupling_shift"))
	var spin := float(Config.get_value("gameplay", "coupling_spin")) * spin_sign
	var need := float(Config.get_value("gameplay", "coupling_step_sec"))
	var use = node("CouplingUse")
	var bar := _ensure_bar()
	use.set_prompt(label)
	bar.close()
	var finished := false
	while not finished:
		while Input.is_action_pressed("interact"):
			await get_tree().process_frame
		await wait_for("coupling")
		bar.begin("ثبّت E · " + label)
		var held := 0.0
		while held < need and Input.is_action_pressed("interact") and use._inside:
			await get_tree().process_frame
			if not Input.is_action_pressed("interact") or not use._inside:
				break
			var d := get_process_delta_time()
			held += d
			var ratio := clampf(held / need, 0.0, 1.0)
			bar.set_ratio(ratio)
			coupling.rotate_object_local(Vector3.UP, spin * d)
			var bob := 0.0
			if from_h == to_h:
				bob = sin(ratio * TAU) * shift
			coupling.position = _coupling_rest + Vector3.UP * (shift * lerpf(from_h, to_h, ratio) + bob)
		finished = held >= need
		if not finished:
			bar.close()
			coupling.position = _coupling_rest + Vector3.UP * shift * from_h
	bar.close()


func _guide(path: String, text: String) -> void:
	_ensure_mark().show_step(node(path), text)


func _clear_guide() -> void:
	if _mark != null:
		_mark.hide_step()


func _ensure_mark() -> Node:
	if _mark == null:
		_mark = load("res://src/ui/step_mark.tscn").instantiate()
		scene_root().add_child(_mark)
	return _mark


func _ensure_bar() -> Node:
	if _bar == null:
		_bar = load("res://src/ui/hold_bar.tscn").instantiate()
		add_child(_bar)
	return _bar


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