extends Node

signal recorded(npc_id: String, event_id: String)

var _events: Dictionary = {}


func reset() -> void:
	_events = {}


func record(npc_id: String, event_id: String) -> void:
	if not _events.has(npc_id):
		_events[npc_id] = []
	if not _events[npc_id].has(event_id):
		_events[npc_id].append(event_id)
		recorded.emit(npc_id, event_id)


func has_event(npc_id: String, event_id: String) -> bool:
	return _events.has(npc_id) and _events[npc_id].has(event_id)


func get_all() -> Dictionary:
	return _events.duplicate(true)


func load_all(saved: Dictionary) -> void:
	_events = saved.duplicate(true)