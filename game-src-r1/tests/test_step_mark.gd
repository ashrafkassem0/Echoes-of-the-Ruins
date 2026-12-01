extends Node


func test_mark_names_the_place_and_stands_over_it():
	var host := Node3D.new()
	add_child(host)
	var spot := Node3D.new()
	spot.position = Vector3(4.0, 1.0, -3.0)
	host.add_child(spot)
	var mark = load("res://src/ui/step_mark.tscn").instantiate()
	host.add_child(mark)
	mark.show_step(spot, "غرفة مها — أغلق الصمام")
	var caption: Label3D = mark.get_node("Caption")
	var banner: Label = mark.get_node("Banner/Panel/Step")
	var shown: bool = mark.visible and caption.text == "غرفة مها — أغلق الصمام" and banner.text == caption.text
	var above: bool = mark.global_position.y > spot.global_position.y
	mark.hide_step()
	var hidden: bool = not mark.visible and not mark.get_node("Banner/Panel").visible
	host.free()
	return shown and above and hidden
