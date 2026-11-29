extends Node


func test_four_lines_in_order():
	var speakers: Array = []
	var cb := func(n): speakers.append(n["speaker"])
	Dialogue.line_shown.connect(cb)
	Dialogue.start("bridge_stops")
	for i in 3:
		Dialogue.advance()
	Dialogue.advance()
	Dialogue.line_shown.disconnect(cb)
	return speakers == ["box", "salma", "box", "salma"] and not Dialogue.active


func test_box_answers_with_thanks():
	var last := [{}]
	var cb := func(n): last[0] = n
	Dialogue.line_shown.connect(cb)
	Dialogue.start("box_ask")
	Dialogue.choose(0)
	Dialogue.line_shown.disconnect(cb)
	var ok: bool = last[0].get("phrase_id") == "ch1.box.thanks.01"
	Dialogue._finish()
	return ok


func test_bridge_has_beat():
	var s: Node = load("res://scenes/bridge.tscn").instantiate()
	var ok: bool = s.has_node("BeatBridgeStops")
	s.free()
	return ok