extends Area3D

@export var exit_path: String = ""
@export var notice_path: String = ""
@export var gate_path: String = ""

var _near := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var notice := get_node_or_null(notice_path) as Label3D
	if notice != null:
		var theme := ThemeDB.get_project_theme()
		if theme != null and theme.default_font != null:
			notice.font = theme.default_font
	refresh()


func _process(_delta: float) -> void:
	refresh()


func refresh() -> void:
	var exit := get_node_or_null(exit_path)
	var open := exit != null and bool(exit.get("enabled"))
	var gate := get_node_or_null(gate_path)
	if gate != null and gate.has_node("Shape"):
		(gate.get_node("Shape") as CollisionShape3D).disabled = open
	if gate != null and gate.has_node("Mesh"):
		gate.get_node("Mesh").visible = not open
	var notice := get_node_or_null(notice_path) as Node3D
	if notice != null:
		notice.visible = _near and not open


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_near = true
		refresh()


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_near = false
		refresh()
