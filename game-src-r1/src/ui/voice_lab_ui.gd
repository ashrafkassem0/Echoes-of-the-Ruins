extends CanvasLayer

var _info: Label
var _hint: Label


func _ready() -> void:
	Voice.active_lamp_id = "lab"
	var box := VBoxContainer.new()
	add_child(box)
	_hint = Label.new()
	_hint.text = "V = تكلّم   R = Red Pulse"
	box.add_child(_hint)
	_info = Label.new()
	box.add_child(_info)
	EventBus.voice_outcome.connect(_on_outcome)
	_render()
	var shadow: Node = load("res://src/voice/shadowing_recorder.gd").new()
	shadow.name = "Shadowing"
	add_child(shadow)
	var phrases: Array = shadow.available_phrases()
	if phrases.is_empty():
		var none := Label.new()
		none.text = "لا عبارات مسجلة بعد."
		box.add_child(none)
	for p in phrases:
		var row := HBoxContainer.new()
		var title := Label.new()
		title.text = p["text"]
		row.add_child(title)
		var listen := Button.new()
		listen.text = "اسمع"
		listen.pressed.connect(shadow.play_original.bind(p))
		row.add_child(listen)
		var rec := Button.new()
		rec.text = "سجّل (ثم اضغط V)"
		rec.pressed.connect(shadow.arm.bind(p))
		row.add_child(rec)
		var mine := Button.new()
		mine.text = "أعد صوتي"
		mine.pressed.connect(shadow.replay_mine)
		row.add_child(mine)
		box.add_child(row)


func _on_outcome(outcome: String, _text: String) -> void:
	_render()
	if outcome == "unavailable":
		_hint.text = "V = تكلّم   R = Red Pulse\nلا مزود صوت. اضغط R."


func _render() -> void:
	var l: Dictionary = Voice.last
	var limit = Config.get_value("voice", "accept_latency_ms")
	var verdict := "—"
	if limit != null and l["outcome"] != "":
		verdict = "PASS" if l["total_ms"] <= int(limit) else "FAIL"
	_info.text = "text: %s\noutcome: %s\nprovider_ms: %s\ntotal_ms: %s\naccept: %s" % [l["text"], l["outcome"], str(l["provider_ms"]), str(l["total_ms"]), verdict]