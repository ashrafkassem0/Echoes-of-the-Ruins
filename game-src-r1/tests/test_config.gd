extends Node


func test_known_key():
	return Config.get_value("world", "water_days_start") == 12


func test_missing_key_returns_null():
	return Config.get_value("world", "no_such_key") == null


func test_null_value():
	return Config.get_value("look", "lut_path") == null


func test_dotted_key():
	return Config.get_value("look", "slots.night.sun_color") == "#6F86C8"


func test_input_action_registered():
	return InputMap.has_action("interact") and InputMap.has_action("cmd_red_pulse")