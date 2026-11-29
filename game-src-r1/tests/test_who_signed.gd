extends Node


func test_plate_then_ammar():
	NpcMemory.reset()
	Journal.reset()
	var lines: Array = []
	var cb := func(n): lines.append(n.get("text_ar", n.get("text", "")))
	Dialogue.line_shown.connect(cb)
	Dialogue.start("who_signed")
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.advance()
	Dialogue.choose(0)
	Dialogue.advance()
	Dialogue.line_shown.disconnect(cb)
	var ok: bool = lines.has("توقيع: فيلان") and lines.back() == "لم تسأل." and NpcMemory.has_event("ammar", "was_asked") and Journal.notes.has("توقيع: فيلان") and not Dialogue.active
	NpcMemory.reset()
	Journal.reset()
	return ok