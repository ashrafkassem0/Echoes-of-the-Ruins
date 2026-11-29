extends CanvasLayer

signal word_revealed(index: int)
signal line_revealed

const PHRASES_PATH := "res://data/phrases/ch1.json"
const SPEAKERS_PATH := "res://data/dialogue/speakers.json"

var revealing := false
var _speakers: Dictionary = {}
var _words: PackedStringArray = []
var _token := 0
var _meaning := ""

@onready var panel: PanelContainer = $Panel
@onready var speaker: Label = $Panel/Box/Speaker
@onready var line: Label = $Panel/Box/Line
@onready var meaning: Label = $Panel/Box/Meaning
@onready var choices: VBoxContainer = $Panel/Box/Choices
@onready var hint: Label = $Panel/Box/Hint


func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SPEAKERS_PATH))
	if typeof(data) == TYPE_DICTIONARY:
		_speakers = data
	panel.visible = false
	Dialogue.line_shown.connect(_on_line)
	Dialogue.choices_shown.connect(_on_choices)
	Dialogue.finished.connect(_on_finished)


func _set_controls(on: bool) -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p != null:
		p.controls_enabled = on


func _open(node: Dictionary) -> void:
	_token += 1
	_clear_choices()
	panel.visible = true
	_set_controls(false)
	if node.has("speaker"):
		speaker.text = _speakers.get(node["speaker"], node["speaker"])
	meaning.visible = false


func _on_line(node: Dictionary) -> void:
	_open(node)
	_meaning = meaning_for(node.get("phrase_id", ""))
	hint.text = "E للمتابعة" + ("  ·  Q المعنى" if _meaning != "" else "")
	if node.has("text"):
		line.text_direction = Control.TEXT_DIRECTION_LTR
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		_reveal(node["text"], _token)
	else:
		line.text_direction = Control.TEXT_DIRECTION_RTL
		line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		line.text = node.get("text_ar", "")
		revealing = false
		line_revealed.emit()


func _reveal(text: String, token: int) -> void:
	_words = text.split(" ")
	revealing = true
	line.text = ""
	var shown := 0
	while shown < _words.size():
		if token != _token:
			return
		shown += 1
		line.text = " ".join(_words.slice(0, shown))
		word_revealed.emit(shown - 1)
		if shown < _words.size():
			await get_tree().create_timer(Config.get_value("gameplay", "word_reveal_sec")).timeout
	if token == _token:
		revealing = false
		line_revealed.emit()


func show_full() -> void:
	_token += 1
	line.text = " ".join(_words)
	revealing = false
	line_revealed.emit()


func _on_choices(list: Array) -> void:
	_open({})
	_meaning = ""
	hint.text = ""
	for i in list.size():
		var c: Dictionary = list[i]
		var b := Button.new()
		b.text = c.get("text", c.get("text_ar", ""))
		if not c.has("text"):
			b.text_direction = Control.TEXT_DIRECTION_RTL
		b.pressed.connect(Dialogue.choose.bind(i))
		choices.add_child(b)
	if choices.get_child_count() > 0:
		(choices.get_child(0) as Button).grab_focus()


func _clear_choices() -> void:
	for c in choices.get_children():
		choices.remove_child(c)
		c.queue_free()


func _on_finished(_id: String) -> void:
	_token += 1
	_clear_choices()
	panel.visible = false
	_set_controls(true)


func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed("interact") and choices.get_child_count() == 0:
		get_viewport().set_input_as_handled()
		if revealing:
			show_full()
		else:
			Dialogue.advance()
	elif event.is_action_pressed("ui_meaning") and _meaning != "":
		meaning.text = _meaning
		meaning.visible = true


func meaning_for(phrase_id: String) -> String:
	if phrase_id == "" or not FileAccess.file_exists(PHRASES_PATH):
		return ""
	var data = JSON.parse_string(FileAccess.get_file_as_string(PHRASES_PATH))
	if typeof(data) != TYPE_ARRAY:
		return ""
	for p in data:
		if p.get("id") == phrase_id and p.get("translation_ar") != null:
			return p["translation_ar"]
	return ""