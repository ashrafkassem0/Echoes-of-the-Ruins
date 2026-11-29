extends Node


func _ready() -> void:
	var total := 0
	var failed := 0
	var files: Array = []
	for f in DirAccess.get_files_at("res://tests"):
		if f.begins_with("test_") and f.ends_with(".gd"):
			files.append(f)
	files.sort()
	for f in files:
		var suite: Node = load("res://tests/" + f).new()
		add_child(suite)
		for m in suite.get_method_list():
			var method_name: String = m["name"]
			if not method_name.begins_with("test_"):
				continue
			total += 1
			var result = suite.call(method_name)
			if typeof(result) == TYPE_BOOL and result:
				print("PASS %s.%s" % [f, method_name])
			else:
				failed += 1
				print("FAIL %s.%s: %s" % [f, method_name, str(result)])
		suite.queue_free()
	print("TOTAL %d FAILED %d" % [total, failed])
	get_tree().quit(failed)