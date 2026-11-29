extends Node

const SAMPLE := {
	"id": "sample",
	"start": "a",
	"nodes": {
		"a": { "speaker": "maha", "text_ar": "سطر", "next": "c" },
		"c": { "choices": [
			{ "text_ar": "نعم.", "next": "d", "sets": { "encouraged_basil": true } },
			{ "text_ar": "مخفي", "next": "", "requires": ["flag:encouraged_basil=true"] }
		], "timeout": "maha_silence_timeout_sec", "timeout_next": "s" },
		"d": { "branches": [ { "requires": ["flag:encouraged_basil=true"], "next": "e" } ], "next": "" },
		"e": { "speaker": "basil", "text": "It worked.", "phrase_id": "P11", "next": "" },
		"s": { "speaker": "maha", "text_ar": "صمت", "next": "" }
	}
}


func _reset() -> void:
	QuestState.reset()


func test_line_then_choices_filtered():
	var shown := [0]
	var cb := func(c): shown[0] = c.size()
	Dialogue.choices_shown.connect(cb)
	Dialogue.start_from_dict(SAMPLE)
	Dialogue.advance()
	Dialogue.choices_shown.disconnect(cb)
	var ok: bool = shown[0] == 1
	Dialogue._finish()
	_reset()
	return ok


func test_choice_sets_flag_and_branch():
	var last := [{}]
	var heard := [""]
	var cb := func(n): last[0] = n
	var hb := func(p): heard[0] = p
	Dialogue.line_shown.connect(cb)
	EventBus.phrase_heard.connect(hb)
	Dialogue.start_from_dict(SAMPLE)
	Dialogue.advance()
	Dialogue.choose(0)
	Dialogue.line_shown.disconnect(cb)
	EventBus.phrase_heard.disconnect(hb)
	var ok: bool = QuestState.get_flag("encouraged_basil") == true and last[0].get("text") == "It worked." and heard[0] == "P11"
	Dialogue._finish()
	_reset()
	return ok


func test_timeout_goes_to_silence_branch():
	var last := [{}]
	var cb := func(n): last[0] = n
	Dialogue.line_shown.connect(cb)
	Dialogue.start_from_dict(SAMPLE)
	Dialogue.advance()
	Dialogue.on_timeout("s")
	Dialogue.line_shown.disconnect(cb)
	var ok: bool = last[0].get("text_ar") == "صمت" and QuestState.get_flag("encouraged_basil") == false
	Dialogue._finish()
	_reset()
	return ok


func test_finish_emits_bus():
	var got := [""]
	var cb := func(id): got[0] = id
	EventBus.dialogue_finished.connect(cb)
	Dialogue.start_from_dict(SAMPLE)
	Dialogue.advance()
	Dialogue.on_timeout("s")
	Dialogue.advance()
	EventBus.dialogue_finished.disconnect(cb)
	var ok: bool = got[0] == "sample" and not Dialogue.active
	_reset()
	return ok