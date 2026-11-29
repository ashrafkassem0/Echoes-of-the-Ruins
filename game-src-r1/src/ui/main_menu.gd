extends Control


func _ready() -> void:
	$Box/Continue.disabled = not SaveSystem.has_save()
	$Box/Start.pressed.connect(SaveSystem.new_game)
	$Box/Continue.pressed.connect(SaveSystem.resume)
	$Box/Credits.pressed.connect(_show_credits)
	$CreditsPanel/Body/Close.pressed.connect(_hide_credits)
	_fill_credits()
	$Box/Start.grab_focus()


func _fill_credits() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://data/config/credits.json"))
	var lines: PackedStringArray = []
	for p in data.get("packs", []):
		lines.append("%s — %s — %s" % [p.get("folder", ""), p.get("author", ""), p.get("license", "")])
	if lines.is_empty():
		$CreditsPanel/Body/CreditsText.text = data.get("empty_ar", "")
	else:
		$CreditsPanel/Body/CreditsText.text = "\n".join(lines)
	$CreditsPanel/Body/CreditsTitle.text = data.get("title_ar", "")


func _show_credits() -> void:
	$CreditsPanel.visible = true
	$CreditsPanel/Body/Close.grab_focus()


func _hide_credits() -> void:
	$CreditsPanel.visible = false
	$Box/Start.grab_focus()