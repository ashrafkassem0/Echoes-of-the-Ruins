extends Node

signal line_shown(node: Dictionary)
signal choices_shown(choices: Array)
signal finished(dialogue_id: String)

const DIALOGUE_DIR := "res://data/dialogue/ch1/"

var active := false
var dialogue_id := ""
var _nodes: Dictionary = {}
var _current: Dictionary = {}
var _choices: Array = []
var _token := 0


func start(id: String) -> bool:
	var path := DIALOGUE_DIR + id + ".json"
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Dialogue: cannot read " + path)
		return false
	start_from_dict(data)
	return true


func start_from_dict(data: Dictionary) -> void:
	dialogue_id = data["id"]
	_nodes = data["nodes"]
	active = true
	_go(data["start"])


func advance() -> void:
	if active and _choices.is_empty():
		_go(_current.get("next", ""))


func choose(index: int) -> void:
	if not active or index < 0 or index >= _choices.size():
		return
	var c: Dictionary = _choices[index]
	_token += 1
	_choices = []
	if c.has("sets"):
		Story.apply_sets(c["sets"])
	_extras(c)
	if c.has("phrase_id") and c.has("text"):
		EventBus.phrase_heard.emit(c["phrase_id"])
	_go(c.get("next", ""))


func check(requires: Array) -> bool:
	for r in requires:
		if not _check_one(r):
			return false
	return true


func _check_one(r: String) -> bool:
	if r.begins_with("flag:"):
		var body := r.trim_prefix("flag:")
		var flag_name := body.get_slice("=", 0)
		var want := body.get_slice("=", 1)
		return str(QuestState.get_flag(flag_name)) == want
	if r.begins_with("memory:"):
		var ev := r.trim_prefix("memory:")
		return NpcMemory.has_event(ev.get_slice(":", 0), ev.get_slice(":", 1))
	push_error("Dialogue: unknown requirement " + r)
	return false


func _extras(d: Dictionary) -> void:
	for m in d.get("memory", []):
		NpcMemory.record(m.get_slice(":", 0), m.get_slice(":", 1))
	if d.has("journal_note"):
		Journal.add_note(d["journal_note"])
	if d.has("give_item"):
		Journal.add_item(d["give_item"])


func _go(node_id: String) -> void:
	if node_id == "":
		_finish()
		return
	if not _nodes.has(node_id):
		push_error("Dialogue: missing node " + node_id)
		_finish()
		return
	var node: Dictionary = _nodes[node_id]
	_current = node
	if node.has("branches"):
		for br in node["branches"]:
			if check(br.get("requires", [])):
				_go(br["next"])
				return
		_go(node.get("next", ""))
		return
	if node.has("sets"):
		Story.apply_sets(node["sets"])
	_extras(node)
	if node.has("choices"):
		_choices = []
		for c in node["choices"]:
			if check(c.get("requires", [])):
				_choices.append(c)
		choices_shown.emit(_choices)
		if node.has("timeout"):
			_wait_timeout(_token, node["timeout"], node.get("timeout_next", ""))
		return
	if not node.has("text") and not node.has("text_ar"):
		_go(node.get("next", ""))
		return
	if node.has("phrase_id") and node.has("text"):
		EventBus.phrase_heard.emit(node["phrase_id"])
	line_shown.emit(node)


func _wait_timeout(token: int, key: String, next_id: String) -> void:
	await get_tree().create_timer(Config.get_value("gameplay", key)).timeout
	if token == _token and active and not _choices.is_empty():
		on_timeout(next_id)


func on_timeout(next_id: String) -> void:
	_token += 1
	_choices = []
	_go(next_id)


func _finish() -> void:
	var id := dialogue_id
	active = false
	_choices = []
	_current = {}
	_token += 1
	finished.emit(id)
	EventBus.dialogue_finished.emit(id)