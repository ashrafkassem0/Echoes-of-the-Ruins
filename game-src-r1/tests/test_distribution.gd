extends Node


func test_menu_has_credits():
	var m: Node = load("res://src/ui/main_menu.tscn").instantiate()
	var ok: bool = m.has_node("Box/Credits") and m.has_node("CreditsPanel/Body/CreditsText") and m.has_node("CreditsPanel/Body/Close")
	m.free()
	return ok


func test_credits_json_readable():
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/config/credits.json"))
	return typeof(data) == TYPE_DICTIONARY and data.has("packs") and data["title_ar"] == "أصول الطرف الثالث"


func test_export_script_copies_stt():
	var t := FileAccess.get_file_as_string("res://scripts/export_win.ps1")
	return t.contains("stt_executable") and t.contains("tools/stt")


func test_main_scene_still_menu():
	return str(ProjectSettings.get_setting("application/run/main_scene")) == "res://src/ui/main_menu.tscn"