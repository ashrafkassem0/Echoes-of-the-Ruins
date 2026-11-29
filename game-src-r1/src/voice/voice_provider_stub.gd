extends VoiceProvider


func recognize(_wav_path: String) -> void:
	failed.emit.call_deferred("unavailable")