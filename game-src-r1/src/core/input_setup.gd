extends Node


func _ready() -> void:
	_register(Config.get_value("input", "actions"))
	if OS.is_debug_build():
		_register(Config.get_value("input", "debug_actions"))


func _register(actions) -> void:
	if typeof(actions) != TYPE_DICTIONARY:
		push_error("InputSetup: actions missing")
		return
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for key_name in actions[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = OS.find_keycode_from_string(key_name)
			InputMap.action_add_event(action_name, event)