extends StaticBody3D


func _ready() -> void:
	var mesh_node := _find_mesh(self)
	if mesh_node == null or mesh_node.mesh == null:
		return
	var shape := mesh_node.mesh.create_trimesh_shape()
	var col := CollisionShape3D.new()
	col.name = "Shape"
	col.shape = shape
	mesh_node.add_child(col)
	mesh_node.visible = false


func _find_mesh(node: Node) -> MeshInstance3D:
	for child in node.get_children():
		if child is MeshInstance3D:
			return child
		var found := _find_mesh(child)
		if found != null:
			return found
	return null
