extends CanvasLayer

@onready var _bar: ProgressBar = $Panel/Box/Bar
@onready var _step: Label = $Panel/Box/Step


func _ready() -> void:
	visible = false
	_bar.value = 0.0


func begin(text: String) -> void:
	visible = true
	_step.text = text
	set_ratio(0.0)


func set_ratio(ratio: float) -> void:
	_bar.value = clampf(ratio, 0.0, 1.0)


func close() -> void:
	visible = false
	_bar.value = 0.0
