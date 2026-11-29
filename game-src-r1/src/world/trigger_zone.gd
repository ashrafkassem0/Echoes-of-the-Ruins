extends Area3D

@export var trigger_id: String = ""
@export var enabled: bool = false


func _ready() -> void:
	body_entered.connect(_on_enter)


func _on_enter(body: Node) -> void:
	if enabled and body.is_in_group("player"):
		EventBus.interacted.emit(trigger_id)