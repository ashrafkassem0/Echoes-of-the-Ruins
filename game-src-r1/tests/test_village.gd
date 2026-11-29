extends Node


func _scene() -> Node:
	return load("res://scenes/village.tscn").instantiate()


func test_required_nodes():
	var s := _scene()
	var missing: Array = []
	for p in ["Sun", "WorldEnvironment", "CanalWater", "WaterCart", "WaterBoard", "Floor_Main/Shape", "DeadCity_1", "Player", "CameraRig", "ToHome", "ToBridge", "Markers/WaterFull", "Markers/WaterEmpty", "Markers/PumpPulseSource", "Markers/basil_workshop", "Markers/basil_alley", "Markers/ammar_workshop", "Markers/square_center"]:
		if not s.has_node(p):
			missing.append(p)
	s.free()
	return true if missing.is_empty() else "missing: " + str(missing)


func test_one_directional_light():
	var s := _scene()
	var n := s.find_children("*", "DirectionalLight3D", true, false).size()
	s.free()
	return n == 1


func test_no_local_lights_yet():
	var s := _scene()
	var n := s.find_children("*", "OmniLight3D", true, false).size() + s.find_children("*", "SpotLight3D", true, false).size()
	s.free()
	return n == 0


func test_alley_blocked_by_cart():
	var s := _scene()
	var cart: Node3D = s.get_node("WaterCart")
	var ok := is_equal_approx(cart.position.z, 0.0) and is_equal_approx(cart.position.x, 40.0)
	s.free()
	return ok