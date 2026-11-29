extends Beat


func run() -> void:
	controls(true)
	node("Bundle").visible = true
	var mu = node("MahaUse")
	mu.set_prompt("اجلس")
	mu.enabled = true
	await wait_for("maha")
	mu.enabled = false
	var maha = node("Maha")
	maha.hold(true)
	await say("silence")
	controls(false)
	await _knot()
	await _knot()
	maha.hold(false)
	var nb = node("NotebookPanel")
	nb.show_line("ch1.notebook.records.01")
	await wait_key("shot_sec")
	nb.close()
	controls(true)
	enable("BedUse")
	await wait_for("bed")
	enable("BedUse", false)
	finish()


func _knot() -> void:
	var b: Node3D = node("Bundle")
	var sec := float(Config.get_value("gameplay", "knot_sec"))
	var k := float(Config.get_value("gameplay", "knot_scale"))
	var tw := create_tween()
	tw.tween_property(b, "scale", Vector3(k, k, k), sec)
	tw.tween_property(b, "scale", Vector3.ONE, sec)
	await tw.finished