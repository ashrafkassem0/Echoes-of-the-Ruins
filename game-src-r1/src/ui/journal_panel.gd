extends CanvasLayer

const PHRASES_PATH := "res://data/phrases/ch1.json"

@onready var panel: PanelContainer = $Panel
@onready var list: VBoxContainer = $Panel/Scroll/List
@onready var reading: Label = $Panel/Scroll/List/Reading


func _ready() -> void:
	panel.visible = false
	Journal.changed.connect(render)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("journal"):
		get_viewport().set_input_as_handled()
		toggle()


func toggle() -> void:
	if Dialogue.active and not panel.visible:
		return
	panel.visible = not panel.visible
	var p = get_tree().get_first_node_in_group("player")
	if p != null:
		p.controls_enabled = not panel.visible
	reading.text = ""
	render()


func _texts() -> Dictionary:
	var out := {}
	if not FileAccess.file_exists(PHRASES_PATH):
		return out
	var data = JSON.parse_string(FileAccess.get_file_as_string(PHRASES_PATH))
	if typeof(data) == TYPE_ARRAY:
		for p in data:
			out[p["id"]] = p.get("text", p["id"])
	return out


func render() -> void:
	for c in list.get_children():
		if c != reading:
			list.remove_child(c)
			c.queue_free()
	var texts := _texts()
	_add_label("أصداء", true)
	for id in Journal.echoes:
		var line: String = texts.get(id, id)
		if Journal.echoes[id]["practiced"]:
			line += "   ✓ مارستها"
		_add_label(line, false)
	_add_label("ملاحظات", true)
	for n in Journal.notes:
		_add_label(n, true)
	_add_label("أشياء", true)
	for item_id in Journal.items:
		var b := Button.new()
		b.text = Journal.item_def(item_id).get("title_ar", item_id)
		b.text_direction = Control.TEXT_DIRECTION_RTL
		b.pressed.connect(func(): reading.text = Journal.read_item(item_id))
		list.add_child(b)
	list.move_child(reading, list.get_child_count() - 1)


func _add_label(text: String, rtl: bool) -> void:
	var l := Label.new()
	l.text = text
	if rtl:
		l.text_direction = Control.TEXT_DIRECTION_RTL
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	list.add_child(l)