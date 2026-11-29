extends Area3D

signal used

@export var interact_id: String = ""
@export var prompt_ar: String = ""
@export var enabled: bool = false:
	set(value):
		enabled = value
		_refresh()

var _inside := false
var _label: Label3D


func _ready() -> void:
	_label = Label3D.new()
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position = Vector3.UP * float(Config.get_value("gameplay", "prompt_height"))
	var theme := ThemeDB.get_project_theme()
	if theme != null and theme.default_font != null:
		_label.font = theme.default_font
	add_child(_label)
	body_entered.connect(_on_enter)
	body_exited.connect(_on_exit)
	_refresh()


func _on_enter(body: Node) -> void:
	if body.is_in_group("player"):
		_inside = true
		_refresh()


func _on_exit(body: Node) -> void:
	if body.is_in_group("player"):
		_inside = false
		_refresh()


func set_prompt(text_ar: String) -> void:
	prompt_ar = text_ar
	_refresh()


func _refresh() -> void:
	if _label == null:
		return
	_label.text = "E · " + prompt_ar
	_label.visible = enabled and _inside


func _unhandled_input(event: InputEvent) -> void:
	if not (enabled and _inside) or Dialogue.active:
		return
	if event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		used.emit()
		EventBus.interacted.emit(interact_id)