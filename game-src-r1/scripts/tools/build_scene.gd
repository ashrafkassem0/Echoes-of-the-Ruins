extends SceneTree

var root3d: Node3D
var look


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		_fail("usage: -- <scene_name>")
		return
	var scene_name: String = args[0]
	var layout = _read_json("res://data/layout/%s.json" % scene_name)
	look = _read_json("res://data/config/look.json")
	if typeof(layout) != TYPE_DICTIONARY or typeof(look) != TYPE_DICTIONARY:
		_fail("cannot read layout or look.json for " + scene_name)
		return
	root3d = Node3D.new()
	root3d.name = layout.get("root_name", scene_name.to_pascal_case())
	_add_environment()
	var markers := Node3D.new()
	markers.name = "Markers"
	_attach(markers, "", true)
	for d in layout.get("nodes", []):
		var n: Node = ClassDB.instantiate(d.get("type", "Node3D"))
		n.name = d["name"]
		_finish(n, d)
		_attach(n, d.get("parent", ""), true)
	for d in layout.get("blocks", []):
		var size := _vec(d.get("size", [1, 1, 1]))
		var mesh := BoxMesh.new()
		mesh.size = size
		var shape := BoxShape3D.new()
		shape.size = size
		_attach(_body(d, mesh, shape, d.get("collision", true)), d.get("parent", ""), true)
	for d in layout.get("cylinders", []):
		var mesh := CylinderMesh.new()
		mesh.top_radius = d["radius"]
		mesh.bottom_radius = d["radius"]
		mesh.height = d["height"]
		var shape := CylinderShape3D.new()
		shape.radius = d["radius"]
		shape.height = d["height"]
		_attach(_body(d, mesh, shape, d.get("collision", false)), d.get("parent", ""), true)
	for d in layout.get("planes", []):
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(d["size"][0], d["size"][1])
		_attach(_body(d, mesh, null, false), d.get("parent", ""), true)
	for d in layout.get("markers", []):
		var m := Marker3D.new()
		m.name = d["name"]
		_finish(m, d)
		_attach(m, "Markers", true)
	for d in layout.get("areas", []):
		var area := Area3D.new()
		area.name = d["name"]
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		var box := BoxShape3D.new()
		box.size = _vec(d.get("size", [1, 1, 1]))
		cs.shape = box
		area.add_child(cs)
		_finish(area, d)
		_attach(area, d.get("parent", ""), true)
	for d in layout.get("instances", []):
		var inst: Node = load(d["scene"]).instantiate()
		inst.name = d["name"]
		_finish(inst, d)
		_attach(inst, d.get("parent", ""), false)
	var packed := PackedScene.new()
	packed.pack(root3d)
	var out := "res://scenes/%s.tscn" % scene_name
	if ResourceSaver.save(packed, out) != OK:
		_fail("cannot save " + out)
		return
	print("BUILT " + out)
	quit(0)


func _add_environment() -> void:
	var day: Dictionary = look["slots"]["day"]
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(day["fog_color"])
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(day["ambient_color"])
	we.environment = env
	_attach(we, "", true)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = look["dir_shadow_max_distance"]
	sun.light_color = Color(day["sun_color"])
	sun.light_energy = day["sun_energy"]
	sun.rotation_degrees = Vector3(day["sun_pitch_deg"], 45, 0)
	_attach(sun, "", true)


func _body(d: Dictionary, mesh: Mesh, shape: Shape3D, collide: bool) -> Node3D:
	var visual := _visual(d, mesh)
	var node: Node3D = visual
	if collide:
		node = StaticBody3D.new()
		if d.get("mesh", true):
			node.add_child(visual)
		var cs := CollisionShape3D.new()
		cs.name = "Shape"
		cs.shape = shape
		node.add_child(cs)
	node.name = d["name"]
	_finish(node, d)
	return node


func _visual(d: Dictionary, mesh: Mesh) -> Node3D:
	var model := str(d.get("model", ""))
	if model != "":
		var packed := load(model) as PackedScene
		if packed == null:
			push_error("build_scene: cannot load " + model)
		else:
			var inst := packed.instantiate()
			inst.name = "Model"
			return inst
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	mi.mesh = mesh
	var mat = _material(d.get("material", ""))
	if mat != null:
		mi.material_override = mat
	return mi


func _finish(node: Node, d: Dictionary) -> void:
	if node is Node3D:
		if d.has("position"):
			node.position = _vec(d["position"])
		if d.has("rotation_deg"):
			node.rotation_degrees = _vec(d["rotation_deg"])
		if d.has("visible"):
			node.visible = d["visible"]
	if d.has("script"):
		node.set_script(load(d["script"]))
	for key in d.get("props", {}):
		node.set(key, _value(d["props"][key]))


func _attach(node: Node, parent_path: String, own_children: bool) -> void:
	var parent: Node = root3d if parent_path == "" else root3d.get_node(parent_path)
	parent.add_child(node)
	_own(node, own_children)


func _own(node: Node, recurse: bool) -> void:
	node.owner = root3d
	if not recurse or node.scene_file_path != "":
		return
	for c in node.get_children():
		_own(c, true)


func _material(mat_name: String):
	if mat_name == "":
		return null
	var path := "res://assets/look/materials/%s.tres" % mat_name
	if not ResourceLoader.exists(path):
		push_warning("build_scene: missing material " + path)
		return null
	return load(path)


func _value(v):
	if typeof(v) == TYPE_ARRAY and v.size() == 3:
		return _vec(v)
	return v


func _vec(a) -> Vector3:
	return Vector3(a[0], a[1], a[2])


func _read_json(path: String):
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _fail(msg: String) -> void:
	push_error("build_scene: " + msg)
	quit(1)