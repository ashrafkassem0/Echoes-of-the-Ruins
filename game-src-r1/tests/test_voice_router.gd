extends Node


func _capture() -> Dictionary:
	var got := {"outcomes": [], "commands": [], "flags": []}
	got["cb_o"] = func(o, _t): got["outcomes"].append(o)
	got["cb_c"] = func(c): got["commands"].append(c)
	got["cb_f"] = func(n, _v): got["flags"].append(n)
	EventBus.voice_outcome.connect(got["cb_o"])
	EventBus.command_recognized.connect(got["cb_c"])
	QuestState.flag_changed.connect(got["cb_f"])
	return got


func _release(got: Dictionary) -> void:
	EventBus.voice_outcome.disconnect(got["cb_o"])
	EventBus.command_recognized.disconnect(got["cb_c"])
	QuestState.flag_changed.disconnect(got["cb_f"])


func test_four_outcomes_touch_nothing_else():
	QuestState.reset()
	var before := QuestState.get_all()
	var got := _capture()
	Voice.busy = true
	Voice._on_recognized("Red Pulse!", 10)
	Voice.busy = true
	Voice._on_recognized("hello there", 10)
	Voice.busy = true
	Voice._on_recognized("", 10)
	Voice.busy = true
	Voice._on_failed("unavailable")
	_release(got)
	var same := QuestState.get_all() == before
	var ok: bool = got["outcomes"] == ["matched", "unmatched", "silent", "unavailable"] and got["commands"] == ["red_pulse"] and got["flags"].is_empty() and same and not Voice.busy
	return ok if ok else "got " + str(got["outcomes"]) + " " + str(got["commands"]) + " flags " + str(got["flags"])


func test_busy_ignores_second_attempt():
	Voice.busy = true
	var accepted: bool = Voice.submit_wav("user://nothing.wav")
	Voice.busy = false
	return accepted == false