extends CharacterBody3D

@export var controls_enabled: bool = true

var dodge_lock := false
var external_velocity := Vector3.ZERO
var _walk_speed: float
var _run_speed: float
var _yaw: float
var _anim: AnimationPlayer
var _idle_anim := ""
var _walk_anim := ""


func _ready() -> void:
	add_to_group("player")
	_walk_speed = Config.get_value("world", "player_walk_speed")
	_run_speed = Config.get_value("world", "player_run_speed")
	_yaw = deg_to_rad(Config.get_value("world", "camera_yaw_deg"))
	$Listener.make_current()
	_bind_anims()
	_place_at_spawn.call_deferred()


func _bind_anims() -> void:
	var model := get_node_or_null("Model")
	if model == null:
		return
	_anim = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if _anim == null:
		return
	for name in _anim.get_animation_list():
		var clip := _anim.get_animation(name)
		if clip:
			clip.loop_mode = Animation.LOOP_LINEAR
		var lower := name.to_lower()
		if "walk" in lower:
			_walk_anim = name
		elif "idle" in lower:
			_idle_anim = name
	_play_anim(_idle_anim)


func _play_anim(name: String) -> void:
	if _anim == null or name == "" or not _anim.has_animation(name):
		return
	if _anim.current_animation == name and _anim.is_playing():
		return
	_anim.play(name, 0.12)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	if dodge_lock:
		velocity.x = external_velocity.x
		velocity.z = external_velocity.z
		move_and_slide()
		return
	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, _yaw)
	var speed := _run_speed if Input.is_action_pressed("run") else _walk_speed
	velocity.x = dir.x * speed
	velocity.z = dir.z * speed
	if dir.length() > 0.0:
		look_at(global_position + dir, Vector3.UP)
		_play_anim(_walk_anim)
	else:
		_play_anim(_idle_anim)
	move_and_slide()


func _place_at_spawn() -> void:
	var spawn: String = SceneRouter.consume_spawn()
	if spawn == "":
		return
	var marker := get_tree().current_scene.get_node_or_null("Markers/" + spawn)
	if marker == null:
		push_warning("Player: no marker " + spawn)
		return
	global_position = marker.global_position