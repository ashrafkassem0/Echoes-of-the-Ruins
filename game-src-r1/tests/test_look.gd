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


func test_expensive_effects_off():
	var s: Node = load("res://scenes/village.tscn").instantiate()
	add_child(s)
	var env: Environment = s.get_node("WorldEnvironment").environment
	var ok: bool = not env.sdfgi_enabled and not env.ssao_enabled and not env.ssr_enabled and not env.ssil_enabled and not env.volumetric_fog_enabled
	s.free()
	return ok