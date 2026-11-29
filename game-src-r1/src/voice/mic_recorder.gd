extends Node

signal shadow_recorded(stream: AudioStreamWAV)

var mode := "command"
var recording := false
var _effect: AudioEffectRecord
var _player: AudioStreamPlayer


func _ready() -> void:
	var bus := AudioServer.get_bus_index("Mic")
	if bus == -1:
		AudioServer.add_bus()
		bus = AudioServer.bus_count - 1
		AudioServer.set_bus_name(bus, "Mic")
		AudioServer.set_bus_mute(bus, true)
		AudioServer.add_bus_effect(bus, AudioEffectRecord.new())
	_effect = AudioServer.get_bus_effect(bus, 0)
	_player = AudioStreamPlayer.new()
	_player.stream = AudioStreamMicrophone.new()
	_player.bus = "Mic"
	add_child(_player)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("voice_push_to_talk") and not event.is_echo():
		start()
	elif event.is_action_released("voice_push_to_talk"):
		stop()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and recording:
		stop()


func start() -> void:
	if recording or (mode == "command" and Voice.busy):
		return
	recording = true
	_player.play()
	_effect.set_recording_active(true)


func stop() -> void:
	if not recording:
		return
	recording = false
	var rec := _effect.get_recording()
	_effect.set_recording_active(false)
	_player.stop()
	if mode == "shadow":
		mode = "command"
		if rec != null:
			shadow_recorded.emit(rec)
		return
	if rec == null:
		Voice._finish("voice", "unavailable", "no_microphone", "", 0, 0)
		return
	var rate: int = Config.get_value("voice", "sample_rate_hz")
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = PcmResampler.to_mono(rec, rate, Config.get_value("voice", "pcm_bytes_per_sample"))
	if OS.is_debug_build():
		wav.save_to_wav(Config.get_value("voice", "voice_raw_path"))
	var path: String = Config.get_value("voice", "voice_tmp_path")
	wav.save_to_wav(path)
	Voice.submit_wav(path)