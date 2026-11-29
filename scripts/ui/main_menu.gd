class_name MainMenu
extends Control
##Main menu: Start Game, Select Spaceship, Select Level, Quit

const GAME_TITLE: String = "SPACE STRIKE"
const MENU_MUSIC: AudioStream = preload("res://assets/audio/music_menu.wav")
const SHIP_PATHS: Array[String] = [
	"res://data/ships/striker.tres",
	"res://data/ships/insurgent.tres",
	"res://data/ships/spitfire.tres",
]
const LEVELS: Array[Dictionary] = [
	{
		"name": "Space Level",
		"description": "Deep space. Fight enemy ships through a dense asteroid field with planets in the distance.",
		"path": "res://scenes/levels/space_level.tscn",
	},
	{
		"name": "Planet Level",
		"description": "Planet surface. Fly low through a rocky canyon with alien trees and a base.",
		"path": "res://scenes/levels/planet_level.tscn",
	},
]

var _ships: Array[ShipStats] = []
var _main_panel: Control
var _ship_panel: ShipSelectPanel
var _level_panel: LevelSelectPanel
var _summary_label: Label


func _ready() -> void:
	
	theme = UiTheme.create()
	AudioManager.play_music(MENU_MUSIC)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ships = _load_ships()
	if _ships.is_empty():
		push_error("MainMenu: no ship stats could be loaded")
		return
	_ensure_defaults()

	_build_background()
	_build_main_panel()

	_ship_panel = ShipSelectPanel.new()
	_ship_panel.setup(_ships)
	_ship_panel.back_requested.connect(_show_panel.bind(_main_panel))
	_ship_panel.ship_chosen.connect(_show_panel.bind(_main_panel))
	add_child(_ship_panel)

	_level_panel = LevelSelectPanel.new()
	_level_panel.setup(LEVELS)
	_level_panel.back_requested.connect(_show_panel.bind(_main_panel))
	_level_panel.level_chosen.connect(_show_panel.bind(_main_panel))
	add_child(_level_panel)

	_show_panel(_main_panel)


func _load_ships() -> Array[ShipStats]:
	var ships: Array[ShipStats] = []
	for path in SHIP_PATHS:
		var stats := load(path) as ShipStats
		if stats == null:
			push_error("MainMenu: could not load ship stats")
		else:
			ships.append(stats)
	return ships


func _ensure_defaults() -> void:
	if GameState.selected_ship_stats == null:
		GameState.selected_ship_stats = _ships[mini(1, _ships.size() - 1)]
	if GameState.selected_level_path.is_empty():
		GameState.selected_level_path = String(LEVELS[0]["path"])


func _build_background() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.02, 0.04, 0.1)
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var stars := Control.new()
	stars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stars)
	stars.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stars.draw.connect(_draw_stars.bind(stars))
	stars.resized.connect(stars.queue_redraw)


func _draw_stars(target: Control) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for _i in 180:
		var point := Vector2(rng.randf() * target.size.x, rng.randf() * target.size.y)
		var brightness: float = rng.randf_range(0.3, 0.9)
		target.draw_circle(point, rng.randf_range(0.8, 2.2), Color(1.0, 1.0, 1.0, brightness))


func _build_main_panel() -> void:
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_main_panel = center

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 22)
	center.add_child(column)

	var title := Label.new()
	title.text = GAME_TITLE
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 120)
	column.add_child(title)

	_summary_label = Label.new()
	_summary_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_summary_label.add_theme_font_size_override("font_size", 34)
	_summary_label.add_theme_color_override("font_color", Color(0.7, 0.85, 1.0))
	column.add_child(_summary_label)

	column.add_child(_make_menu_button("START GAME", _on_start_pressed))
	column.add_child(_make_menu_button("SELECT SPACESHIP", _on_ships_pressed))
	column.add_child(_make_menu_button("SELECT LEVEL", _on_levels_pressed))
	column.add_child(_make_menu_button("QUIT", _on_quit_pressed))


func _make_menu_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(640.0, 110.0)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 44)
	button.pressed.connect(action)
	return button


func _show_panel(panel: Control) -> void:
	_main_panel.visible = panel == _main_panel
	_ship_panel.visible = panel == _ship_panel
	_level_panel.visible = panel == _level_panel
	_update_summary()


func _update_summary() -> void:
	var level_name: String = ""
	for level in LEVELS:
		if level["path"] == GameState.selected_level_path:
			level_name = String(level["name"])
	_summary_label.text = "Ship: %s      Level: %s" % [GameState.selected_ship_stats.ship_name, level_name]


func _on_start_pressed() -> void:
	GameState.change_scene(GameState.selected_level_path)


func _on_ships_pressed() -> void:
	_ship_panel.refresh()
	_show_panel(_ship_panel)


func _on_levels_pressed() -> void:
	_level_panel.refresh()
	_show_panel(_level_panel)


func _on_quit_pressed() -> void:
	get_tree().quit()
