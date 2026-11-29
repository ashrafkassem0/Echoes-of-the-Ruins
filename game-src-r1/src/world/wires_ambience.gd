extends Node

@export var positional: bool = false


func _ready() -> void:
	var path = Config.get_value("world", "wires_loop_path")
	if path == null or not ResourceLoader.exists(path):
		return
	var stream = load(path)
	if stream is AudioStreamOggVorbis or stream is AudioStreamMP3:
		stream.loop = true
	var player: Node = AudioStreamPlayer3D.new() if positional else AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	player.play()