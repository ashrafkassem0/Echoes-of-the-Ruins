class_name VoiceLatencyLog
extends RefCounted

const HEADER := "time,source,outcome,text,provider_ms,total_ms"


func append(source: String, outcome: String, text: String, provider_ms: int, total_ms: int) -> void:
	var path: String = Config.get_value("voice", "latency_log_path")
	var f: FileAccess
	if FileAccess.file_exists(path):
		f = FileAccess.open(path, FileAccess.READ_WRITE)
		f.seek_end()
	else:
		f = FileAccess.open(path, FileAccess.WRITE)
		f.store_line(HEADER)
	var clean := text.replace(",", " ").replace("\n", " ")
	f.store_line(",".join([Time.get_datetime_string_from_system(), source, outcome, clean, str(provider_ms), str(total_ms)]))
	f.close()