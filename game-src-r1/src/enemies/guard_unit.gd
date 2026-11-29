extends CharacterBody3D

signal state_changed(state: String)
signal defeated

@export var warning_text: String = ""
@export var warning_phrase_id: String = ""
@export var active: bool = true

var state := "idle"
var _state_time := 0.0
var _target: Node3D


func _ready() -> void:
	add_to_group("enemy")
	$Warning.text = warning_text
	enter("idle")
	EventBus.command_recognized.connect(_on_command)
	$Health.died.connect(_on_died)


func g(key: String) -> float:
	return float(Config.get_value("gameplay", key))


func enter(new_state: String) -> void:
	state = new_state
	_state_time = 0.0
	$TelegraphLine.visible = new_state == "telegraph"
	$Warning.visible = new_state == "telegraph" and warning_text != ""
	if new_state == "telegraph" and warning_phrase_id != "":
		EventBus.phrase_heard.emit(warning_phrase_id)
	state_changed.emit(new_state)


func _physics_process(delta: float) -> void:
	if not active:
		return
	if _target == null:
		_target = get_tree().get_first_node_in_group("player")
	if _target != null:
		tick(delta, _target.global_position)


func tick(delta: float, target_pos: Vector3) -> void:
	_state_time += delta
	var to := target_pos - global_position
	to.y = 0.0
	var dist := to.length()
	if state == "frozen":
		if _state_time >= g("red_pulse_freeze_sec"):
			$Parts/Head.material_override = null
			enter("recovery")
		return
	if state == "defeat":
		return
	if state == "idle":
		if dist <= g("guard_detect_radius"):
			enter("detect")
	elif state == "detect":
		if dist > g("guard_detect_radius"):
			enter("idle")
		elif dist <= g("guard_attack_range"):
			velocity = Vector3.ZERO
			enter("telegraph")
		else:
			look_at(global_position + to, Vector3.UP)
			velocity = to.normalized() * g("guard_move_speed")
			move_and_slide()
	elif state == "telegraph":
		if _state_time >= g("guard_telegraph_sec"):
			enter("attack")
			_strike()
			enter("recovery")
	elif state == "recovery":
		if _state_time >= g("guard_recovery_sec"):
			enter("detect" if dist <= g("guard_detect_radius") else "idle")


func _strike() -> void:
	for b in $AttackArea.get_overlapping_bodies():
		if b.is_in_group("player") and b.has_node("Health"):
			b.get_node("Health").take_damage(int(g("guard_attack_damage")))


func _on_command(command_id: String) -> void:
	if command_id != "red_pulse" or state == "defeat":
		return
	if _target == null:
		_target = get_tree().get_first_node_in_group("player")
	if _target == null:
		return
	if global_position.distance_to(_target.global_position) <= g("red_pulse_range"):
		freeze()


func freeze() -> void:
	velocity = Vector3.ZERO
	$Parts/Head.material_override = load("res://assets/look/materials/lamp_off.tres")
	enter("frozen")


func _on_died() -> void:
	enter("defeat")
	var root := get_parent()
	var impulse := g("defeat_impulse")
	var life := g("defeat_parts_lifetime_sec")
	for part in $Parts.get_children():
		var xf: Transform3D = part.global_transform
		var body := RigidBody3D.new()
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = (part.mesh as BoxMesh).size
		shape.shape = box
		body.add_child(shape)
		$Parts.remove_child(part)
		body.add_child(part)
		part.transform = Transform3D.IDENTITY
		root.add_child(body)
		body.global_transform = xf
		var dir := Vector3(randf_range(-1.0, 1.0), 1.0, randf_range(-1.0, 1.0)).normalized()
		body.apply_central_impulse(dir * impulse)
		get_tree().create_timer(life).timeout.connect(body.queue_free)
	$Shape.set_deferred("disabled", true)
	defeated.emit()
	get_tree().create_timer(life).timeout.connect(queue_free)