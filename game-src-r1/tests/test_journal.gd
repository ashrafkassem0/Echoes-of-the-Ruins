extends Node


func test_heard_then_practiced():
	Journal.reset()
	EventBus.phrase_heard.emit("P07")
	EventBus.phrase_practiced.emit("P07")
	var ok: bool = Journal.echoes["P07"]["heard"] and Journal.echoes["P07"]["practiced"]
	Journal.reset()
	return ok


func test_note_from_dialogue_once():
	Journal.reset()
	var d := {"id": "n", "start": "a", "nodes": {"a": {"speaker": "nader", "text_ar": "س", "journal_note": "مها لاحظت.", "next": ""}}}
	Dialogue.start_from_dict(d)
	Dialogue._finish()
	Dialogue.start_from_dict(d)
	Dialogue._finish()
	var ok: bool = Journal.notes.size() == 1 and Journal.notes[0] == "مها لاحظت."
	Journal.reset()
	return ok


func test_item_read_returns_text():
	Journal.reset()
	Journal.add_item("test_item")
	var ok: bool = Journal.read_item("test_item") == "نص الاختبار" and Journal.read_item("missing") == ""
	Journal.reset()
	return ok


func test_save_roundtrip():
	Journal.reset()
	Journal.mark_heard("P01")
	Journal.add_note("ملاحظة")
	var saved := Journal.get_all()
	Journal.reset()
	Journal.load_all(saved)
	var ok: bool = Journal.echoes.has("P01") and Journal.notes.has("ملاحظة")
	Journal.reset()
	return ok