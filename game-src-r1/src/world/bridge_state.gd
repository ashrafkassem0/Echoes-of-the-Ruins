extends Node


func _ready() -> void:
	apply.call_deferred()


func apply() -> void:
	var root := get_parent()
	root.get_node("BridgeArms").set_angle(ChapterState.arms_deg_now())
	EventBus.pump_state_changed.emit(ChapterState.pump_state_now())
	root.get_node("BasilFigure").visible = Story.current_beat == "bridge_stops" and QuestState.get_flag("encouraged_basil")
	if ChapterState.after("who_signed"):
		root.get_node("BoxDoor").visible = false
	if ChapterState.after("guard_unit"):
		root.get_node("GuardUnit").queue_free()