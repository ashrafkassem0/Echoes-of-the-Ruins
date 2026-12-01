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


func test_two_rooms_around_a_living_room():
	var s := _scene()
	var nader_wall: Node3D = s.get_node("PartNaderN")
	var maha_wall: Node3D = s.get_node("PartMahaN")
	var bed: Vector3 = s.get_node("Bed").global_position
	var maha_bed: Vector3 = s.get_node("MahaBed").global_position
	var table: Vector3 = s.get_node("Table").global_position
	var window: Vector3 = s.get_node("Window").global_position
	var west: bool = bed.x < nader_wall.global_position.x
	var east: bool = maha_bed.x > maha_wall.global_position.x
	var middle: bool = table.x > nader_wall.global_position.x and table.x < maha_wall.global_position.x and window.x > nader_wall.global_position.x and window.x < maha_wall.global_position.x
	s.free()
	return west and east and middle


func test_interactables_start_disabled():
	var s := _scene()
	var ok := true
	for n in ["RadioUse", "BedUse", "NotebookUse", "ValveUse", "CouplingUse", "MahaUse", "PackageUse", "LetterUse", "ToVillage"]:
		ok = ok and s.get_node(n).enabled == false
	s.free()
	return ok


func test_door_blocks_until_the_task_is_done():
	var s := _scene()
	var shape: CollisionShape3D = s.get_node("DoorGate/Shape")
	var notice: Label3D = s.get_node("DoorNotice")
	var sense = s.get_node("DoorGate/DoorSense")
	var shut: bool = not shape.disabled and notice.text == "لم تنتهِ من المهمة الموكلة إليك." and not notice.visible
	sense._on_body_entered(s.get_node("Player"))
	var warned: bool = notice.visible
	s.get_node("ToVillage").enabled = true
	sense.refresh()
	var open: bool = shape.disabled and not s.get_node("DoorGate/Mesh").visible and not notice.visible
	s.free()
	return shut and warned and open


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