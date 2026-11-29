extends Node

var active_lamp_id: String = ""
var busy := false
var provider: VoiceProvider
var last := {"outcome": "", "text": "", "provider_ms": 0, "total_ms": 0}

var _parser := CommandParser.new()
var _log := VoiceLatencyLog.new()
var _started_ms := 0
var _wav_path := ""


func _ready() -> void:
	var script_path := "res://src/voice/voice_provider_stub.gd"
	if Config.get_value("voice", "provider") == "local" and ResourceLoader.exists("res://src/voice/voice_provider_local.gd"):
		script_path = "res://src/voice/voice_provider_local.gd"
	provider = load(script_path).new()
	add_child(provider)
	provider.recognized.connect(_on_recognized)
	provider.failed.connect(_on_failed)
	var mic: Node = load("res://src/voice/mic_recorder.gd").new()
	mic.name = "Mic"
	add_child(mic)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cmd_red_pulse"):
		_finish("key", "matched", "red pulse", "red_pulse", 0, 0)


func submit_wav(wav_path: String) -> bool:
	if busy:
		return false
	busy = true
	_wav_path = wav_path
	_started_ms = Time.get_ticks_msec()
	provider.recognize(wav_path)
	return true


func _on_recognized(text: String, elapsed_ms: int) -> void:
	var total := Time.get_ticks_msec() - _started_ms
	var command_id := _parser.match_command(text)
	var outcome := "matched"
	if _parser.normalize(text) == "":
		outcome = "silent"
	elif command_id == "":
		outcome = "unmatched"
	_finish("voice", outcome, text, command_id, elapsed_ms, total)


func _on_failed(reason: String) -> void:
	var total := Time.get_ticks_msec() - _started_ms
	_finish("voice", "unavailable", reason, "", 0, total)


func _finish(source: String, outcome: String, text: String, command_id: String, provider_ms: int, total_ms: int) -> void:
	last = {"outcome": outcome, "text": text, "provider_ms": provider_ms, "total_ms": total_ms}
	_log.append(source, outcome, text, provider_ms, total_ms)
	EventBus.voice_outcome.emit(outcome, text)
	if outcome == "matched":
		EventBus.lamp_state_requested.emit(active_lamp_id, "steady_red")
		EventBus.command_recognized.emit(command_id)
	elif outcome == "unmatched":
		EventBus.lamp_state_requested.emit(active_lamp_id, "amber_hum")
	elif outcome == "silent":
		EventBus.lamp_state_requested.emit(active_lamp_id, "off")
	if source == "voice":
		if _wav_path != "" and FileAccess.file_exists(_wav_path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(_wav_path))
		_wav_path = ""
		busy = false