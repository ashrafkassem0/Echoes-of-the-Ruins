class_name Phrases
extends RefCounted

const PHRASES_PATH := "res://data/phrases/ch1.json"


static func all() -> Array:
	if not FileAccess.file_exists(PHRASES_PATH):
		return []
	var data = JSON.parse_string(FileAccess.get_file_as_string(PHRASES_PATH))
	return data if typeof(data) == TYPE_ARRAY else []


static func text(phrase_id: String) -> String:
	for p in all():
		if p["id"] == phrase_id:
			return p["text"]
	push_error("Phrases: unknown id " + phrase_id)
	return ""