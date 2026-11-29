extends Node


func _reset() -> void:
	QuestState.reset()
	Story.current_beat = ""


func test_required_nodes():
	var s: Node = load("res://scenes/bridge.tscn").instantiate()
	var missing: Array = []
	for p in ["Sun", "LookApplier", "BridgeArms", "BridgeState", "ArmPivot_A/Arm_A", "GreenBox", "BoxDoor", "BoxPlate", "CableCar", "LocalUnit", "PushHand", "Plunger", "LocalLamp", "GuardUnit", "Ammar", "Salma", "BasilFigure", "Player", "Hud", "Markers/CableEnd", "Markers/BoxFront", "Markers/ammar_box", "BoxUse", "ManualUse", "LocalUnitZone"]:
		if not s.has_node(p):
			missing.append(p)
	s.free()
	return true if missing.is_empty() else "missing: " + str(missing)


func test_one_local_light():
	var s: Node = load("res://scenes/bridge.tscn").instantiate()
	var n := s.find_children("*", "OmniLight3D", true, false).size() + s.find_children("*", "SpotLight3D", true, false).size()
	s.free()
	return n == 1


func test_chapter_state_pump():
	_reset()
	var a := ChapterState.pump_state_now()
	Story.apply_sets({"bridge_stopped": true})
	Story.current_beat = "safe_method"
	var b := ChapterState.pump_state_now()
	Story.apply_sets({"bridge_method": "shortcut"})
	Story.current_beat = "guard_unit"
	var c := ChapterState.pump_state_now()
	_reset()
	return a == "beating" and b == "silent" and c == "limping"


func test_chapter_state_arms():
	_reset()
	Story.apply_sets({"bridge_stopped": true})
	Story.current_beat = "first_echo"
	var frozen := ChapterState.arms_deg_now()
	Story.current_beat = "silence"
	var down := ChapterState.arms_deg_now()
	_reset()
	return is_equal_approx(frozen, float(Config.get_value("gameplay", "bridge_frozen_deg"))) and is_zero_approx(down)