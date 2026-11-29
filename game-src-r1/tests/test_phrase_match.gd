extends Node

const SOURCES := ["res://docs/canon/01_STORY.md", "res://docs/canon/06_PHRASES.md"]
const FORBIDDEN := ["The bridge didn’t move last night. Strange, right?", "I can fix it."]


func _sources() -> String:
	var all := ""
	for p in SOURCES:
		all += FileAccess.get_file_as_string(p) + "\n"
	return all


func _dialogue_files() -> Array:
	var out: Array = []
	var dir := DirAccess.open("res://data/dialogue/ch1")
	if dir == null:
		return out
	for f in dir.get_files():
		if f.ends_with(".json"):
			out.append("res://data/dialogue/ch1/" + f)
	return out


func _texts_in_dialogue(path: String) -> Array:
	var out: Array = []
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	for id in data["nodes"]:
		var n: Dictionary = data["nodes"][id]
		if n.has("text"):
			out.append(n["text"])
		for c in n.get("choices", []):
			if c.has("text"):
				out.append(c["text"])
	return out


func test_sources_readable():
	var s := _sources()
	return true if s.length() > SOURCES.size() else "cannot read 01_STORY.md / 06_PHRASES.md"


func test_phrases_match_sources():
	var s := _sources()
	var bad: Array = []
	for p in Phrases.all():
		if not s.contains(p["text"]):
			bad.append(p["id"])
	return true if bad.is_empty() else "not in sources: " + str(bad)


func test_phrase_count_and_ids_unique():
	var ids := {}
	for p in Phrases.all():
		ids[p["id"]] = true
	return Phrases.all().size() == 23 and ids.size() == 23


func test_dialogue_text_matches_sources():
	var s := _sources()
	var bad: Array = []
	for f in _dialogue_files():
		for t in _texts_in_dialogue(f):
			if not s.contains(t):
				bad.append(f.get_file() + ": " + t)
	return true if bad.is_empty() else "not in sources: " + str(bad)


func test_dialogue_links_exist():
	var bad: Array = []
	for f in _dialogue_files():
		var data = JSON.parse_string(FileAccess.get_file_as_string(f))
		var nodes: Dictionary = data["nodes"]
		if not nodes.has(data["start"]):
			bad.append(f.get_file() + ": start")
		for id in nodes:
			var n: Dictionary = nodes[id]
			var links: Array = [n.get("next", ""), n.get("timeout_next", "")]
			for c in n.get("choices", []):
				links.append(c.get("next", ""))
			for b in n.get("branches", []):
				links.append(b.get("next", ""))
			for l in links:
				if l != "" and not nodes.has(l):
					bad.append(f.get_file() + ": " + id + " -> " + l)
	return true if bad.is_empty() else str(bad)


func test_forbidden_lines_absent():
	var files: Array = _dialogue_files()
	files.append(Phrases.PHRASES_PATH)
	for f in files:
		var t := FileAccess.get_file_as_string(f)
		for x in FORBIDDEN:
			if t.contains(x):
				return "forbidden line in " + f
	return true