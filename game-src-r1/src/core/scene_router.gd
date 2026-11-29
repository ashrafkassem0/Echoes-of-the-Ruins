extends Node

var _pending_spawn := ""


func current_scene_name() -> String:
	var s := get_tree().current_scene
	if s == null:
		return ""
	return s.scene_file_path.get_file().get_basename()


func go(scene_name: String, spawn: String = "") -> void:
	_pending_spawn = spawn
	get_tree().change_scene_to_file.call_deferred("res://scenes/%s.tscn" % scene_name)


func consume_spawn() -> String:
	var s := _pending_spawn
	_pending_spawn = ""
	return s