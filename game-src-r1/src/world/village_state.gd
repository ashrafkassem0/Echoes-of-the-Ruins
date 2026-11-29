extends Node


func _ready() -> void:
	apply.call_deferred()


func _after(beat_id: String) -> bool:
	var ids := Story.beat_ids()
	return ids.find(Story.current_beat) > ids.find(beat_id)


func apply() -> void:
	var root := get_parent()
	root.get_node("BridgeArms").set_angle(ChapterState.arms_deg_now())
	EventBus.pump_state_changed.emit(ChapterState.pump_state_now())
	if ChapterState.after("bread_and_news"):
		root.get_node("BoardText").visible = true
		if QuestState.get_flag("encouraged_basil"):
			root.get_node("WaterCart").position = root.get_node("Markers/CartAside").position
			root.get_node("ToolOnDoor").visible = true
		else:
			root.get_node("ToolInScrap").visible = true
	var evening := ChapterState.after("who_signed")
	root.get_node("SalmaVillage").visible = evening
	root.get_node("Blueprint").visible = evening and QuestState.get_flag("encouraged_basil")
	if ChapterState.after("what_changed"):
		root.get_node("VillageCaravan").position = root.get_node("Markers/CaravanNear").position