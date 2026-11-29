extends VoiceProvider

var executable = null
var args: Array = []
var model = null
var _thread: Thread


func _ready() -> void:
	executable = Config.get_value("voice", "stt_executable")
	var a = Config.get_value("voice", "stt_args")
	args = a if a != null else []
	model = Config.get_value("voice", "stt_model")


func recognize(wav_path: String) -> void:
	if executable == null:
		failed.emit.call_deferred("unavailable")
		return
	_thread = Thread.new()
	_thread.start(_work.bind(ProjectSettings.globalize_path(wav_path)))


func _work(wav_abs: String) -> void:
	_deliver.call_deferred(run_blocking(wav_abs))


func _deliver(result: Dictionary) -> void:
	_thread.wait_to_finish()
	_thread = null
	if result["ok"]:
		recognized.emit(result["text"], result["elapsed_ms"])
	else:
		failed.emit(result["reason"])


func resolve(path: String) -> String:
	if path.is_absolute_path():
		return path
	var base := ProjectSettings.globalize_path("res://") if OS.has_feature("editor") else OS.get_executable_path().get_base_dir()
	return base.path_join(path)


func run_blocking(wav_abs: String) -> Dictionary:
	var final_args: Array = []
	for a in args:
		var s := str(a).replace("{wav}", wav_abs)
		if model != null:
			s = s.replace("{model}", resolve(str(model)))
		final_args.append(s)
	var output: Array = []
	var t0 := Time.get_ticks_msec()
	var code := OS.execute(resolve(str(executable)), final_args, output, false, false)
	var elapsed := Time.get_ticks_msec() - t0
	if code != 0:
		return {"ok": false, "reason": "process_error", "text": "", "elapsed_ms": elapsed}
	var text := ""
	for chunk in output:
		for line in str(chunk).split("\n"):
			if line.strip_edges() != "":
				text = line.strip_edges()
	return {"ok": true, "reason": "", "text": text, "elapsed_ms": elapsed}