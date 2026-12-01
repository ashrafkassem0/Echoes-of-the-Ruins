extends Node3D

@export var target_path: NodePath
@export var use_pitch_override: bool = false
@export var pitch_override_deg: float = -15.0

var _target: Node3D


func _ready() -> void:
	rotation_degrees.y = Config.get_value("world", "camera_yaw_deg")
	var cam: Camera3D = $Camera
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = Config.get_value("world", "camera_ortho_size")
	var pitch_deg: float = pitch_override_deg if use_pitch_override else Config.get_value("world", "camera_pitch_deg")
	var dist: float = Config.get_value("world", "camera_distance")
	cam.rotation_degrees.x = pitch_deg
	var pitch := deg_to_rad(pitch_deg)
	cam.position = Vector3(0.0, -sin(pitch) * dist, cos(pitch) * dist)
	cam.current = true
	if not target_path.is_empty():
		_target = get_node(target_path)


func _process(_delta: float) -> void:
	if _target == null:
		_target = get_tree().get_first_node_in_group("player")
	if _target != null:
		global_position = _target.global_position