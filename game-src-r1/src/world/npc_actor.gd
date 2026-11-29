extends CharacterBody3D

signal arrived(marker_name: String)

@export var npc_id: String = ""
@export var scene_name: String = ""

var schedule: Dictionary = {}
var current_state: String = "idle"
var target_marker: String = ""
var _walking := false
var _held := false


func _ready() -> void:
	add_to_group("npc")
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/schedules/%s.json" % npc_id))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("npc_actor: no schedule for " + npc_id)
		return
	schedule = data["slots"]
	$Tag.visible = OS.is_debug_build()
	GameState.time_slot_changed.connect(_on_slot_changed)
	_apply_slot(GameState.time_slot, false)


func hold(value: bool) -> void:
	_held = value
	if value:
		_walking = false
		velocity = Vector3.ZERO


func marker_for(slot: String) -> String:
	var parts: PackedStringArray = schedule[slot]["anchor"].split("/")
	if parts[0] != scene_name:
		return ""
	return parts[1]


func _on_slot_changed(slot: String) -> void:
	if not _held:
		_apply_slot(slot, visible)


func _apply_slot(slot: String, walk: bool) -> void:
	current_state = schedule[slot]["state"]
	target_marker = marker_for(slot)
	if target_marker == "":
		visible = false
		_walking = false
		return
	var marker: Node3D = owner.get_node_or_null("Markers/" + target_marker) if owner != null else null
	if marker == null:
		push_warning("npc_actor: missing marker " + target_marker)
		return
	visible = true
	if walk:
		_walking = true
	else:
		global_position = marker.global_position
		_walking = false
	_update_tag()


func _physics_process(_delta: float) -> void:
	if not _walking or _held:
		return
	var marker: Node3D = owner.get_node("Markers/" + target_marker)
	var to := marker.global_position - global_position
	to.y = 0.0
	if to.length() <= Config.get_value("world", "npc_arrive_distance"):
		_walking = false
		velocity = Vector3.ZERO
		_update_tag()
		arrived.emit(target_marker)
		return
	velocity = to.normalized() * Config.get_value("world", "npc_walk_speed")
	look_at(global_position + to, Vector3.UP)
	move_and_slide()
	$Tag.text = npc_id + " : walk"


func _update_tag() -> void:
	$Tag.text = npc_id + " : " + current_state