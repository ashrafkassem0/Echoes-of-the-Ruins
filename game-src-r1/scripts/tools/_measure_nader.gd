extends SceneTree

func _initialize() -> void:
	process_frame.connect(_run, CONNECT_ONE_SHOT)

func _run() -> void:
	var packed: PackedScene = load("res://src/player/player.tscn")
	var player: Node3D = packed.instantiate()
	root.add_child(player)
	var anim := player.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim == null:
		print("NO_ANIM")
		_dump(player.get_node("Model"), 0)
	else:
		print("ANIMS ", anim.get_animation_list())
	var mesh := player.find_child("Object_01", true, false) as MeshInstance3D
	if mesh == null:
		print("NO_MESH")
		_dump(player.get_node("Model"), 0)
	else:
		var local := mesh.get_aabb()
		var xf := mesh.global_transform
		var box := AABB()
		var first := true
		for i in 8:
			var point: Vector3 = xf * local.get_endpoint(i)
			if first:
				box = AABB(point, Vector3.ZERO)
				first = false
			else:
				box = box.expand(point)
		print("FEET ", box.position.y, " HEAD ", box.position.y + box.size.y, " SIZE ", box.size)
	quit()

func _dump(node: Node, depth: int) -> void:
	print("  ".repeat(depth), node.name, " ", node.get_class())
	for child in node.get_children():
		_dump(child, depth + 1)
