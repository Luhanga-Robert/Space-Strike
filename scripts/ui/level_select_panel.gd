class_name LevelSelectPanel
extends Control
##Level selection screen

signal back_requested
signal level_chosen

var _levels: Array[Dictionary] = []
var _buttons: Array[Button] = []


func setup(levels: Array[Dictionary]) -> void:
	_levels = levels
	_build()
	refresh()


##Highlights the level currently stored in GameState
func refresh() -> void:
	for i in _buttons.size():
		var is_selected: bool = _levels[i]["path"] == GameState.selected_level_path
		_buttons[i].modulate = Color(0.6, 1.0, 0.7) if is_selected else Color.WHITE


func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 36)
	center.add_child(column)

	var title := Label.new()
	title.text = "SELECT LEVEL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	column.add_child(title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	column.add_child(row)
	for i in _levels.size():
		var button := Button.new()
		button.text = "%s:\n\n%s" % [_levels[i]["name"], _levels[i]["description"]]
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(620.0, 300.0)
		button.add_theme_font_size_override("font_size", 36)
		button.pressed.connect(_on_level_pressed.bind(i))
		row.add_child(button)
		_buttons.append(button)

	var back := Button.new()
	back.text = "BACK"
	back.custom_minimum_size = Vector2(320.0, 100.0)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.add_theme_font_size_override("font_size", 38)
	back.pressed.connect(func() -> void: back_requested.emit())
	column.add_child(back)


func _on_level_pressed(index: int) -> void:
	GameState.selected_level_path = String(_levels[index]["path"])
	refresh()
	level_chosen.emit()
