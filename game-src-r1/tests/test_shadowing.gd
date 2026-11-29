extends Node


func test_empty_list_without_audio():
	var s: Node = load("res://src/voice/shadowing_recorder.gd").new()
	add_child(s)
	var list: Array = s.available_phrases()
	var ok := true
	for p in list:
		ok = ok and p.get("audio") != null
	s.free()
	return ok


func test_practiced_emitted():
	var s: Node = load("res://src/voice/shadowing_recorder.gd").new()
	add_child(s)
	var got: Array = []
	var cb := func(id): got.append(id)
	EventBus.phrase_practiced.connect(cb)
	s.current_id = "P02"
	s._on_shadow_recorded(AudioStreamWAV.new())
	EventBus.phrase_practiced.disconnect(cb)
	s.free()
	return got == ["P02"]