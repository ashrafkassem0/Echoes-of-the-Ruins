extends Node


func _make() -> Node:
	var p: Node = load("res://src/voice/voice_provider_local.gd").new()
	add_child(p)
	return p


func test_reads_last_line_of_process():
	var p := _make()
	p.executable = "C:/Windows/System32/cmd.exe"
	p.args = ["/c", "echo", "red", "pulse"]
	var r: Dictionary = p.run_blocking("unused.wav")
	p.free()
	return r["ok"] and r["text"] == "red pulse"


func test_process_error():
	var p := _make()
	p.executable = "C:/Windows/System32/cmd.exe"
	p.args = ["/c", "exit", "3"]
	var r: Dictionary = p.run_blocking("unused.wav")
	p.free()
	return not r["ok"] and r["reason"] == "process_error"


func test_placeholders_replaced():
	var p := _make()
	p.executable = "C:/Windows/System32/cmd.exe"
	p.args = ["/c", "echo", "{wav}"]
	var r: Dictionary = p.run_blocking("C:/tmp/x.wav")
	p.free()
	return r["text"] == "C:/tmp/x.wav"