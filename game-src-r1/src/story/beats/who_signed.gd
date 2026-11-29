extends Beat


func run() -> void:
	controls(true)
	var p: Node3D = player()
	var west: Vector3 = node("Markers/CableStart").global_position
	var east: Vector3 = node("Markers/CableEnd").global_position
	if p.global_position.distance_to(east) < p.global_position.distance_to(west):
		enable("CableUseE")
		await wait_for("cable_e")
		enable("CableUseE", false)
		await ride_cable("CableEnd", "CableStart")
	var box = node("BoxUse")
	box.set_prompt("افتح الصندوق")
	box.enabled = true
	await wait_for("box")
	box.enabled = false
	node("BoxDoor").visible = false
	var ammar = node("Ammar")
	ammar.hold(true)
	await say("who_signed")
	ammar.hold(false)
	finish()