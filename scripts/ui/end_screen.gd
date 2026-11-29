class_name EndScreen
extends Control
##Full screen overlay used for the pause menu, Game Over and Level Complete


var _title: Label
var _info: Label
var _primary_button: Button
var _secondary_button: Button


func _init() -> void:
	theme = UiTheme.create()
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build()


func show_pause() -> void:
	_title.text = "PAUSED"
	_info.text = ""
	_configure_buttons("Resume", _resume, "Main Menu", GameState.go_to_main_menu)
	_open()


func show_game_over() -> void:
	_title.text = "GAME OVER"
	_info.text = "Your ship was destroyed."
	_configure_buttons("Continue", GameState.reload_current_level, "Quit", GameState.go_to_main_menu)
	_open()


func show_level_complete(time_seconds: float) -> void:
	_title.text = "LEVEL COMPLETE"
	_info.text = "Time taken: %s" % LevelController.format_time(time_seconds)
	_configure_buttons("Replay", GameState.reload_current_level, "Main Menu", GameState.go_to_main_menu)
	_open()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.7)
	add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 28)
	center.add_child(column)

	_title = _make_label(80)
	column.add_child(_title)
	_info = _make_label(44)
	column.add_child(_info)
	_primary_button = _make_button()
	column.add_child(_primary_button)
	_secondary_button = _make_button()
	column.add_child(_secondary_button)


func _make_label(font_size: int) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _make_button() -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(520.0, 100.0)
	button.add_theme_font_size_override("font_size", 42)
	return button


func _configure_buttons(
	primary_text: String, primary_action: Callable, secondary_text: String, secondary_action: Callable
) -> void:
	_set_button(_primary_button, primary_text, primary_action)
	_set_button(_secondary_button, secondary_text, secondary_action)


func _set_button(button: Button, text: String, action: Callable) -> void:
	button.text = text
	for connection in button.pressed.get_connections():
		button.pressed.disconnect(connection["callable"])
	button.pressed.connect(action)


func _open() -> void:
	Input.action_release("fire")
	visible = true
	get_tree().paused = true
	_primary_button.grab_focus()


func _resume() -> void:
	visible = false
	get_tree().paused = false
