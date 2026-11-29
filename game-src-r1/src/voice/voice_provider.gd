class_name VoiceProvider
extends Node

signal recognized(text: String, elapsed_ms: int)
signal failed(reason: String)


func recognize(_wav_path: String) -> void:
	failed.emit.call_deferred("unavailable")