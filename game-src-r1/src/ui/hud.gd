extends CanvasLayer

var _health: Node


func _ready() -> void:
	$Box/Pips/Pip.visible = false
	$Box/Hint.visible = false
	EventBus.voice_outcome.connect(_on_voice_outcome)


func _process(_delta: float) -> void:
	if _health != null:
		return
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_node("Health"):
		_health = player.get_node("Health")
		_health.damaged.connect(func(_a, _c): render())
		render()


func render() -> void:
	var pips: HBoxContainer = $Box/Pips
	for c in pips.get_children():
		if c.name != "Pip":
			c.queue_free()
	for i in _health.current:
		var p: ColorRect = $Box/Pips/Pip.duplicate()
		p.name = "Pip_%d" % i
		p.visible = true
		pips.add_child(p)


func pip_count() -> int:
	var n := 0
	for c in $Box/Pips.get_children():
		if c.name != "Pip" and not c.is_queued_for_deletion():
			n += 1
	return n


func _on_voice_outcome(outcome: String, _text: String) -> void:
	if outcome != "unavailable":
		return
	$Box/Hint.visible = true
	await get_tree().create_timer(Config.get_value("gameplay", "hint_sec")).timeout
	$Box/Hint.visible = false