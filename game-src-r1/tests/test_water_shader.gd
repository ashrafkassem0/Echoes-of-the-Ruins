extends Node


func test_material_uses_shader():
	var m = load("res://assets/look/materials/canal_water.tres")
	return m is ShaderMaterial and m.shader != null


func test_no_forbidden_reads():
	var code := FileAccess.get_file_as_string("res://assets/look/shaders/canal_water.gdshader")
	for bad in ["SCREEN_TEXTURE", "DEPTH_TEXTURE", "hint_screen_texture", "hint_depth_texture", "VERTEX"]:
		if code.contains(bad):
			return "forbidden token in shader: " + bad
	return true