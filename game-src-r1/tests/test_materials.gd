extends Node

const DIR := "res://assets/look/materials/"


func _albedo_is(mat_name: String, hex: String) -> bool:
	var m: StandardMaterial3D = load(DIR + mat_name + ".tres")
	return m != null and m.albedo_color.is_equal_approx(Color(hex))


func _emission_is(mat_name: String, hex: String) -> bool:
	var m: StandardMaterial3D = load(DIR + mat_name + ".tres")
	return m != null and m.emission_enabled and m.emission.is_equal_approx(Color(hex))


func test_base_colors():
	var ok := _albedo_is("plaster", "#E9B872") and _albedo_is("clay", "#C97B4A") and _albedo_is("copper", "#B87333") and _albedo_is("canal_bed", "#0E6F7A") and _albedo_is("shadow", "#3E2F55") and _albedo_is("lamp_off", "#3E2F55") and _albedo_is("iron_silhouette", "#59626F") and _albedo_is("ink", "#1E2D4D")
	return ok if ok else "a base color does not match palette.md"


func test_emission_colors():
	var ok := _emission_is("lamp_red", "#FF3B30") and _emission_is("lamp_amber", "#FFB02E") and _emission_is("box_green", "#3CCB6A") and _emission_is("window_warm", "#FFC987") and _emission_is("copper", "#F0A25E")
	return ok if ok else "an emission color does not match palette.md"


func test_silhouette_has_no_emission():
	var m: StandardMaterial3D = load(DIR + "iron_silhouette.tres")
	return not m.emission_enabled