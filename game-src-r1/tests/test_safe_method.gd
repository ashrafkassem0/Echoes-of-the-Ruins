extends Node


func _reset() -> void:
	QuestState.reset()
	NpcMemory.reset()


func test_safe_costs_one_day():
	_reset()
	var start := int(QuestState.get_flag("water_days_left"))
	Dialogue.start("ammar_method")
	Dialogue.advance()
	Dialogue.choose(0)
	var ok: bool = QuestState.get_flag("bridge_method") == "safe" and int(QuestState.get_flag("water_days_left")) == start - 1
	_reset()
	return ok


func test_shortcut_keeps_days():
	_reset()
	var start := int(QuestState.get_flag("water_days_left"))
	Dialogue.start("ammar_method")
	Dialogue.advance()
	Dialogue.choose(1)
	var ok: bool = QuestState.get_flag("bridge_method") == "shortcut" and int(QuestState.get_flag("water_days_left")) == start
	_reset()
	return ok


func test_ammar_line_has_curly_apostrophe():
	return Phrases.text("ch1.ammar.dispute.03").contains("you’ll")