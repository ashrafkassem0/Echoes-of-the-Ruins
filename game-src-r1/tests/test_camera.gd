extends Node


func test_rig_is_orthographic():
	var rig: Node3D = load("res://src/player/camera_rig.tscn").instantiate()
	add_child(rig)
	var cam: Camera3D = rig.get_node("Camera")
	var ok: bool = cam.projection == Camera3D.PROJECTION_ORTHOGONAL and is_equal_approx(cam.size, Config.get_value("world", "camera_ortho_size")) and is_equal_approx(rig.rotation_degrees.y, Config.get_value("world", "camera_yaw_deg"))
	rig.free()
	return ok if ok else "camera rig settings do not match world.json"