extends CanvasLayer

var running := false
var minutes := 0.0
var _struck := false

@onready var estimate: RichTextLabel = $Panel/Box/Estimate
@onready var actual: Label = $Panel/Box/Actual


func _ready() -> void:
	$Panel.visible = false


func show_line(phrase_id: String) -> void:
	$Panel.visible = true
	estimate.text = Phrases.text(phrase_id)
	actual.text = ""
	_struck = false
	EventBus.phrase_heard.emit(phrase_id)


func start_counter() -> void:
	minutes = 0.0
	running = true


func stop_counter() -> void:
	running = false


func close() -> void:
	running = false
	$Panel.visible = false


func _process(delta: float) -> void:
	if not running:
		return
	minutes += delta * float(Config.get_value("gameplay", "notebook_minutes_per_real_sec"))
	actual.text = "الفعلي: %d د" % int(minutes)
	var est := int(Config.get_value("gameplay", "estimate_minutes_coupling"))
	if not _struck and minutes > est:
		_struck = true
		estimate.text = estimate.text.replace(" %d " % est, " [s]%d[/s] " % est)