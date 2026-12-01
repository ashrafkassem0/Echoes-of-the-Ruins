extends CharacterBody3D

signal arrived(marker_name: String)

@export var npc_id: String = ""
@export var scene_name: String = ""

var schedule: Dictionary = {}
var current_state: String = "idle"
var target_marker: String = ""
var _walking := false
var _held := false
var _anim: AnimationPlayer
var _idle_anim := ""
var _walk_anim := ""

# glTF up (+Y) lies along the bed's long axis; glTF face (+Z) points up.
const _BED_LIE_BASIS := Basis(Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0))
var _bed_lie_offset := Vector3.ZERO


func _ready() -> void:
	add_to_group("npc")
	var lie: Array = Config.get_value("world", "bed_lie_offset")
	_bed_lie_offset = Vector3(lie[0], lie[1], lie[lie.size() - 1])
	_attach_model()
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/schedules/%s.json" % npc_id))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("npc_actor: no schedule for " + npc_id)
		return
	schedule = data["slots"]
	$Tag.visible = OS.is_debug_build()
	GameState.time_slot_changed.connect(_on_slot_changed)
	_apply_slot(GameState.time_slot, false)
	_sync_anim()


func _attach_model() -> void:
	var path := "res://assets/characters/%s/%s_rigged.glb" % [npc_id, npc_id]
	if npc_id == "" or not ResourceLoader.exists(path):
		return
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var model := packed.instantiate()
	model.name = "Model"
	model.rotation.y = PI
	add_child(model)
	if has_node("Body"):
		$Body.visible = false
	_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		return
	for clip_name in _anim.get_animation_list():
		var clip := _anim.get_animation(clip_name)
		if clip:
			clip.loop_mode = Animation.LOOP_LINEAR
		var lower := clip_name.to_lower()
		if "walk" in lower:
			_walk_anim = clip_name
		elif "idle" in lower:
			_idle_anim = clip_name


func _sync_anim() -> void:
	var clip_name := _walk_anim if _walking and not _held else _idle_anim
	if _anim == null or clip_name == "" or not _anim.has_animation(clip_name):
		return
	if _anim.current_animation == clip_name and _anim.is_playing():
		return
	_anim.play(clip_name, 0.12)


func hold(value: bool) -> void:
	_held = value
	if value:
		_walking = false
		velocity = Vector3.ZERO
	_apply_pose()
	_sync_anim()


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
		_apply_pose()
		_sync_anim()
		return
	var marker: Node3D = owner.get_node_or_null("Markers/" + target_marker) if owner != null else null
	if marker == null:
		push_warning("npc_actor: missing marker " + target_marker)
		_apply_pose()
		_sync_anim()
		return
	visible = true
	if walk:
		_walking = true
	else:
		global_position = marker.global_position
		_walking = false
	_apply_pose()
	_update_tag()
	_sync_anim()


func _physics_process(_delta: float) -> void:
	if not _walking or _held:
		_sync_anim()
		return
	var marker: Node3D = owner.get_node("Markers/" + target_marker)
	var to := marker.global_position - global_position
	to.y = 0.0
	if to.length() <= Config.get_value("world", "npc_arrive_distance"):
		_walking = false
		velocity = Vector3.ZERO
		if target_marker.ends_with("_bed"):
			global_position = marker.global_position
		_apply_pose()
		_update_tag()
		arrived.emit(target_marker)
		_sync_anim()
		return
	velocity = to.normalized() * Config.get_value("world", "npc_walk_speed")
	look_at(global_position + to, Vector3.UP)
	move_and_slide()
	$Tag.text = npc_id + " : walk"
	_sync_anim()


func _on_bed() -> bool:
	if current_state != "sleep" or _walking or _held or not target_marker.ends_with("_bed"):
		return false
	var marker := _marker(target_marker)
	if marker == null:
		return false
	return global_position.distance_to(marker.global_position) <= Config.get_value("world", "npc_arrive_distance")


func _marker(marker_name: String) -> Node3D:
	if owner == null:
		return null
	return owner.get_node_or_null("Markers/" + marker_name) as Node3D


func _apply_pose() -> void:
	var model := get_node_or_null("Model") as Node3D
	var lying := _on_bed()
	if lying:
		var marker := _marker(target_marker)
		if marker != null:
			global_rotation = marker.global_rotation
	if model != null:
		if lying:
			model.transform = Transform3D(_BED_LIE_BASIS, _bed_lie_offset)
		else:
			model.position = Vector3.ZERO
			model.rotation = Vector3(0, PI, 0)
	if has_node("Shape"):
		$Shape.disabled = lying


func _update_tag() -> void:
	$Tag.text = npc_id + " : " + current_state