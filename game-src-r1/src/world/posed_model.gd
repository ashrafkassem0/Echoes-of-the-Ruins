extends Node3D


func _ready() -> void:
	var anim := find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim == null:
		return
	var idle := ""
	for clip_name in anim.get_animation_list():
		var clip := anim.get_animation(clip_name)
		if clip:
			clip.loop_mode = Animation.LOOP_LINEAR
		if "idle" in clip_name.to_lower():
			idle = clip_name
	if idle != "":
		anim.play(idle)
