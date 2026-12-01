extends Node

@export var sun_path: NodePath = ^"../Sun"
@export var environment_path: NodePath = ^"../WorldEnvironment"

var _tween: Tween


func _ready() -> void:
	GameState.time_slot_changed.connect(_on_slot_changed)
	EventBus.look_reload_requested.connect(_on_reload)
	apply_static()
	apply_slot_now(GameState.time_slot)


func _sun() -> DirectionalLight3D:
	return get_node(sun_path)


func _env() -> Environment:
	return get_node(environment_path).environment


func _look(key: String):
	return Config.get_value("look", key)


func apply_static() -> void:
	var env := _env()
	var tonemaps := {"linear": Environment.TONE_MAPPER_LINEAR, "reinhardt": Environment.TONE_MAPPER_REINHARDT, "filmic": Environment.TONE_MAPPER_FILMIC, "aces": Environment.TONE_MAPPER_ACES}
	env.tonemap_mode = tonemaps.get(_look("tonemap"), Environment.TONE_MAPPER_FILMIC)
	env.glow_enabled = true
	env.glow_intensity = _look("glow_intensity")
	env.glow_strength = _look("glow_strength")
	env.glow_hdr_threshold = _look("glow_hdr_threshold")
	env.fog_enabled = true
	env.fog_density = _look("fog_density")
	env.volumetric_fog_enabled = _look("volumetric_fog")
	env.sdfgi_enabled = false
	env.ssao_enabled = false
	env.ssr_enabled = false
	env.ssil_enabled = false
	env.adjustment_enabled = true
	env.adjustment_saturation = _look("adjust_saturation")
	env.adjustment_contrast = _look("adjust_contrast")
	var lut = _look("lut_path")
	env.adjustment_color_correction = load(lut) if lut != null else null
	env.background_mode = Environment.BG_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_sky_contribution = 0.0
	var sun := _sun()
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = _look("dir_shadow_max_distance")
	var vp := get_viewport()
	var msaa := {"off": Viewport.MSAA_DISABLED, "2x": Viewport.MSAA_2X, "4x": Viewport.MSAA_4X, "8x": Viewport.MSAA_8X}
	vp.msaa_3d = msaa.get(_look("msaa_3d"), Viewport.MSAA_DISABLED)
	var ssaa := {"off": Viewport.SCREEN_SPACE_AA_DISABLED, "fxaa": Viewport.SCREEN_SPACE_AA_FXAA}
	vp.screen_space_aa = ssaa.get(_look("screen_space_aa"), Viewport.SCREEN_SPACE_AA_DISABLED)
	vp.use_taa = _look("use_taa")


func apply_slot_now(slot: String) -> void:
	if _tween != null:
		_tween.kill()
	var s: Dictionary = _look("slots." + slot)
	var sun := _sun()
	var env := _env()
	sun.light_color = Color(s["sun_color"])
	sun.light_energy = s["sun_energy"]
	sun.rotation_degrees.x = s["sun_pitch_deg"]
	env.ambient_light_color = Color(s["ambient_color"])
	env.ambient_light_energy = s["ambient_energy"]
	env.fog_light_color = Color(s["fog_color"])
	env.fog_density = s["fog_density"]
	env.background_color = Color(s["fog_color"])


func blend_to(slot: String) -> void:
	if _tween != null:
		_tween.kill()
	var s: Dictionary = _look("slots." + slot)
	var t: float = _look("slot_blend_sec")
	var sun := _sun()
	var env := _env()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(sun, "light_color", Color(s["sun_color"]), t)
	_tween.tween_property(sun, "light_energy", float(s["sun_energy"]), t)
	_tween.tween_property(sun, "rotation_degrees:x", float(s["sun_pitch_deg"]), t)
	_tween.tween_property(env, "ambient_light_color", Color(s["ambient_color"]), t)
	_tween.tween_property(env, "ambient_light_energy", float(s["ambient_energy"]), t)
	_tween.tween_property(env, "fog_light_color", Color(s["fog_color"]), t)
	_tween.tween_property(env, "fog_density", float(s["fog_density"]), t)
	_tween.tween_property(env, "background_color", Color(s["fog_color"]), t)


func _on_slot_changed(slot: String) -> void:
	blend_to(slot)


func _on_reload() -> void:
	apply_static()
	apply_slot_now(GameState.time_slot)