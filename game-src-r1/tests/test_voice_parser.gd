extends Node


func test_normalize():
	var p := CommandParser.new()
	return p.normalize("  Red   Pulse! ") == "red pulse"


func test_match_variants():
	var p := CommandParser.new()
	return p.match_command("Red Pulse.") == "red_pulse" and p.match_command("RED PULSE!") == "red_pulse"


func test_no_match():
	var p := CommandParser.new()
	return p.match_command("red please") == "" and p.match_command("") == "" and p.match_command("red") == ""


func test_edit_distance():
	var p := CommandParser.new()
	return p.edit_distance("red pulse", "red pulse") == 0 and p.edit_distance("red pulse", "red pulze") == 1