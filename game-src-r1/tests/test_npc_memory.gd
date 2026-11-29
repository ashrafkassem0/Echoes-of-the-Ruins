extends Node

const SAMPLE := {
	"id": "mem",
	"start": "q",
	"nodes": {
		"q": { "choices": [ { "text_ar": "نعم.", "next": "r", "memory": ["maha:lied_about_eating"] } ] },
		"r": { "branches": [ { "requires": ["memory:maha:lied_about_eating"], "next": "x" } ], "next": "" },
		"x": { "speaker": "maha", "text_ar": "تذكرت", "next": "" }
	}
}


func test_record_once_and_query():
	NpcMemory.reset()
	NpcMemory.record("maha", "noticed")
	NpcMemory.record("maha", "noticed")
	var ok: bool = NpcMemory.has_event("maha", "noticed") and NpcMemory.get_all()["maha"].size() == 1 and not NpcMemory.has_event("basil", "noticed")
	NpcMemory.reset()
	return ok


func test_dialogue_records_and_branches_on_memory():
	NpcMemory.reset()
	var last := [{}]
	var cb := func(n): last[0] = n
	Dialogue.line_shown.connect(cb)
	Dialogue.start_from_dict(SAMPLE)
	Dialogue.choose(0)
	Dialogue.line_shown.disconnect(cb)
	var ok: bool = NpcMemory.has_event("maha", "lied_about_eating") and last[0].get("text_ar") == "تذكرت"
	Dialogue._finish()
	NpcMemory.reset()
	return ok


func test_load_all_restores():
	NpcMemory.reset()
	NpcMemory.load_all({"ammar": ["was_asked"]})
	var ok: bool = NpcMemory.has_event("ammar", "was_asked")
	NpcMemory.reset()
	return ok