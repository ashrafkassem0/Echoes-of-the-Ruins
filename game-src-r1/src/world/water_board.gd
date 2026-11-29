extends Label3D


func _ready() -> void:
	var theme := ThemeDB.get_project_theme()
	if theme != null and theme.default_font != null:
		font = theme.default_font
	QuestState.flag_changed.connect(_on_flag)
	render()


func _on_flag(flag_name: String, _value) -> void:
	if flag_name == "water_days_left":
		render()


func render() -> void:
	var words: Dictionary = Config.get_value("world", "water_board_words")
	text = words.get(str(int(QuestState.get_flag("water_days_left"))), "")