extends Node


func _scene() -> Node:
	var s: Node = load("res://scenes/home.tscn").instantiate()
	add_child(s)
	return s


func test_required_nodes():
	var s := _scene()
	var missing: Array = []
	for p in ["Sun", "WorldEnvironment", "LookApplier", "WindowCamera", "RadioLamp", "Maha", "Player", "CameraRig", "PanelLine1", "PanelLine2", "BasinWater", "Markers/BasinFull", "Markers/maha_kitchen", "Markers/FromVillage", "RadioUse", "BedUse", "ToVillage", "Layan", "Bundle", "DeadCity_1"]:
		if not s.has_node(p):
			missing.append(p)
	s.free()
	return true if missing.is_empty() else "missing: " + str(missing)


func test_interactables_start_disabled():
	var s := _scene()
	var ok := true
	for n in ["RadioUse", "BedUse", "NotebookUse", "ValveUse", "CouplingUse", "MahaUse", "PackageUse", "LetterUse", "ToVillage"]:
		ok = ok and s.get_node(n).enabled == false
	s.free()
	return ok


func test_one_local_light():
	var s := _scene()
	var n := s.find_children("*", "OmniLight3D", true, false).size() + s.find_children("*", "SpotLight3D", true, false).size()
	s.free()
	return n == 1


func test_interactable_emits_bus_when_used():
	var s := _scene()
	var got := [""]
	var cb := func(id): got[0] = id
	EventBus.interacted.connect(cb)
	var use = s.get_node("RadioUse")
	use.enabled = true
	use._inside = true
	var ev := InputEventAction.new()
	ev.action = "interact"
	ev.pressed = true
	use._unhandled_input(ev)
	EventBus.interacted.disconnect(cb)
	s.free()
	return got[0] == "radio"