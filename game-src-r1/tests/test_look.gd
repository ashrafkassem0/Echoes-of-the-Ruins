extends Node


func test_evening_applied():
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	var applier = s.get_node("LookApplier")
	applier.apply_slot_now("evening")
	var sun: DirectionalLight3D = s.get_node("Sun")
	var env: Environment = s.get_node("WorldEnvironment").environment
	var ok: bool = sun.light_color.is_equal_approx(Color("#FF9A55")) and env.fog_light_color.is_equal_approx(Color("#C97A6B")) and env.ambient_light_color.is_equal_approx(Color("#6E4F8C")) and is_equal_approx(sun.rotation_degrees.x, -15.0)
	s.free()
	return ok if ok else "evening slot does not match look.json"


func test_night_covers_and_morning_keeps_the_colors():
	var s: Node = load("res://scenes/home.tscn").instantiate()
	add_child(s)
	var applier = s.get_node("LookApplier")
	var sun: DirectionalLight3D = s.get_node("Sun")
	var env: Environment = s.get_node("WorldEnvironment").environment
	applier.apply_slot_now("night")
	var night_energy := sun.light_energy
	var night_ambient := env.ambient_light_color.get_luminance()
	var night_fog := env.fog_density
	applier.apply_slot_now("morning")
	var morning_clear: bool = sun.light_energy > night_energy and env.ambient_light_color.get_luminance() < 0.4 and env.fog_density < night_fog
	var night_dark: bool = night_ambient < 0.12 and night_energy < 0.2
	s.free()
	return night_dark and morning_clear


func test_expensive_effects_off():
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	var env: Environment = s.get_node("WorldEnvironment").environment
	var ok: bool = not env.sdfgi_enabled and not env.ssao_enabled and not env.ssr_enabled and not env.ssil_enabled and not env.volumetric_fog_enabled
	s.free()
	return ok