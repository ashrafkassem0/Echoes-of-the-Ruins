extends Node

signal finished(summary: Dictionary)

const LOG_PATH := "user://perf_log.csv"
const HEADER := "time,gpu,scene,slot,frames,avg_ms,max_ms,avg_draw_calls,video_mem_mb,msaa_3d,screen_space_aa,use_taa"

var running := false
var _quit_when_done := false
var _elapsed := 0.0
var _frames := 0
var _sum_ms := 0.0
var _max_ms := 0.0
var _sum_draw := 0.0


func _ready() -> void:
	if OS.get_cmdline_user_args().has("--perf-probe"):
		_quit_when_done = true
		start.call_deferred()


func start() -> void:
	if running:
		return
	running = true
	_elapsed = 0.0
	_frames = 0
	_sum_ms = 0.0
	_max_ms = 0.0
	_sum_draw = 0.0
	print("PERF start")


func _process(delta: float) -> void:
	if not running:
		return
	var ms := delta * float(Config.get_value("look", "perf_ms_per_sec"))
	_frames += 1
	_sum_ms += ms
	_max_ms = maxf(_max_ms, ms)
	_sum_draw += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	_elapsed += delta
	if _elapsed >= float(Config.get_value("look", "perf_probe_sec")):
		_finish()


func _finish() -> void:
	running = false
	var scene := get_tree().current_scene
	var row := [
		Time.get_datetime_string_from_system(),
		RenderingServer.get_video_adapter_name(),
		scene.scene_file_path if scene != null else "",
		GameState.time_slot,
		str(_frames),
		"%.2f" % (_sum_ms / _frames),
		"%.2f" % _max_ms,
		"%.1f" % (_sum_draw / _frames),
		"%.1f" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / float(Config.get_value("look", "perf_bytes_per_mb"))),
		str(Config.get_value("look", "msaa_3d")),
		str(Config.get_value("look", "screen_space_aa")),
		str(Config.get_value("look", "use_taa")),
	]
	var line := ",".join(row)
	var f: FileAccess
	if FileAccess.file_exists(LOG_PATH):
		f = FileAccess.open(LOG_PATH, FileAccess.READ_WRITE)
		f.seek_end()
	else:
		f = FileAccess.open(LOG_PATH, FileAccess.WRITE)
		f.store_line(HEADER)
	f.store_line(line)
	f.close()
	print("PERF " + line)
	finished.emit({"line": line})
	if _quit_when_done:
		get_tree().quit()