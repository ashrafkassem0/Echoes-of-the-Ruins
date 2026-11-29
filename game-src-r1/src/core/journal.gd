# [[TODO:D10]]
extends Node

signal changed
signal item_read(item_id: String)

const ITEMS_PATH := "res://data/journal/items.json"

var echoes: Dictionary = {}
var notes: Array = []
var items: Array = []
var _item_defs: Dictionary = {}


func _ready() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(ITEMS_PATH))
	if typeof(data) == TYPE_DICTIONARY:
		_item_defs = data
	EventBus.phrase_heard.connect(mark_heard)
	EventBus.phrase_practiced.connect(mark_practiced)


func reset() -> void:
	echoes = {}
	notes = []
	items = []


func mark_heard(phrase_id: String) -> void:
	if not echoes.has(phrase_id):
		echoes[phrase_id] = {"heard": true, "practiced": false}
		changed.emit()


func mark_practiced(phrase_id: String) -> void:
	mark_heard(phrase_id)
	echoes[phrase_id]["practiced"] = true
	changed.emit()


func add_note(text_ar: String) -> void:
	if not notes.has(text_ar):
		notes.append(text_ar)
		changed.emit()


func add_item(item_id: String) -> void:
	if not _item_defs.has(item_id):
		push_error("Journal: unknown item " + item_id)
		return
	if not items.has(item_id):
		items.append(item_id)
		changed.emit()


func item_def(item_id: String) -> Dictionary:
	return _item_defs.get(item_id, {})


func read_item(item_id: String) -> String:
	if not items.has(item_id):
		return ""
	var d := item_def(item_id)
	if d.has("sets"):
		Story.apply_sets(d["sets"])
	item_read.emit(item_id)
	return d.get("read_text_ar", "")


func get_all() -> Dictionary:
	return {"echoes": echoes.duplicate(true), "notes": notes.duplicate(), "items": items.duplicate()}


func load_all(saved: Dictionary) -> void:
	echoes = saved.get("echoes", {}).duplicate(true)
	notes = saved.get("notes", []).duplicate()
	items = saved.get("items", []).duplicate()
	changed.emit()