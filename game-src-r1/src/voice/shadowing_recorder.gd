extends Node

const PHRASES_PATH := "res://data/phrases/ch1.json"

var current_id: String = ""
var last_take: AudioStreamWAV
var _player: AudioStreamPlayer


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	add_child(_player)
	Voice.get_node("Mic").shadow_recorded.connect(_on_shadow_recorded)


func available_phrases() -> Array:
	if not FileAccess.file_exists(PHRASES_PATH):
		return []
	var data = JSON.parse_string(FileAccess.get_file_as_string(PHRASES_PATH))
	var out: Array = []
	if typeof(data) != TYPE_ARRAY:
		return out
	for p in data:
		if p.get("audio") != null and ResourceLoader.exists(p["audio"]):
			out.append(p)
	return out


func play_original(phrase: Dictionary) -> void:
	current_id = phrase["id"]
	_player.stream = load(phrase["audio"])
	_player.play()


func arm(phrase: Dictionary) -> void:
	current_id = phrase["id"]
	Voice.get_node("Mic").mode = "shadow"


func replay_mine() -> void:
	if last_take != null:
		_player.stream = last_take
		_player.play()


func _on_shadow_recorded(stream: AudioStreamWAV) -> void:
	last_take = stream
	replay_mine()
	if current_id != "":
		EventBus.phrase_practiced.emit(current_id)