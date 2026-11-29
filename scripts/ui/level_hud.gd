class_name LevelHud
extends CanvasLayer
##the HUD of the game

const ICON_SKULL: Texture2D = preload("res://assets/ui/icon_skull.png")
const GOOD_COLOR: Color = Color(0.25, 0.85, 0.35)
const WARN_COLOR: Color = Color(0.95, 0.7, 0.2)
const DANGER_COLOR: Color = Color(0.9, 0.2, 0.2)

var _waypoint: WaypointMarker
var _controller: LevelController
var _health_bar: ProgressBar
var _health_value: Label
var _objective_label: Label
var _timer_label: Label
var _banner_label: Label
var _end_screen: EndScreen
var _banner_tween: Tween


func setup(controller: LevelController) -> void:
	_controller = controller
	layer = 10
	_build_ui()
	controller.player_spawned.connect(_on_player_spawned)
	controller.kills_changed.connect(_on_kills_changed)
	controller.objective_completed.connect(_on_objective_completed)
	controller.level_completed.connect(_on_level_completed)
	controller.player_died.connect(_on_player_died)


func _process(_delta: float) -> void:
	if _controller == null:
		return
	_timer_label.text = LevelController.format_time(_controller.elapsed_time)
	if _controller.is_objective_complete and _controller.is_running:
		var ship: PlayerShip = _controller.player
		if ship != null and is_instance_valid(ship):
			var distance: float = ship.global_position.distance_to(
   				_controller.exit_gate.global_position
   			)
			_objective_label.text = "Reach the gate: %d m" % int(distance)

func _build_ui() -> void:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var markers := EnemyMarkers.new()
	markers.icon_texture = ICON_SKULL
	root.add_child(markers)
	markers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	
	_waypoint = WaypointMarker.new()
	_waypoint.target = _controller.exit_gate
	root.add_child(_waypoint)

	_build_top_bar(root)

	_banner_label = _make_label(56, HORIZONTAL_ALIGNMENT_CENTER)
	_banner_label.visible = false
	root.add_child(_banner_label)
	_banner_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_banner_label.offset_top = 170.0
	_banner_label.offset_bottom = 250.0

	_end_screen = EndScreen.new()
	root.add_child(_end_screen)
	_build_menu_button(root)


func _build_top_bar(root: Control) -> void:
	var bar := HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_left = 32.0
	bar.offset_right = -32.0
	bar.offset_top = 24.0
	bar.offset_bottom = 130.0

	var hull_box := VBoxContainer.new()
	hull_box.custom_minimum_size = Vector2(440.0, 0.0)
	hull_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(hull_box)
	hull_box.add_child(_make_label(28, HORIZONTAL_ALIGNMENT_LEFT, "HEALTH"))

	_health_bar = ProgressBar.new()
	_health_bar.custom_minimum_size = Vector2(440.0, 34.0)
	_health_bar.show_percentage = false
	_health_bar.max_value = 100.0
	_health_bar.value = 100.0
	_health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hull_box.add_child(_health_bar)

	_health_value = _make_label(26, HORIZONTAL_ALIGNMENT_LEFT)
	hull_box.add_child(_health_value)

	_objective_label = _make_label(36, HORIZONTAL_ALIGNMENT_CENTER)
	_objective_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(_objective_label)

	_timer_label = _make_label(36, HORIZONTAL_ALIGNMENT_RIGHT)
	_timer_label.custom_minimum_size = Vector2(160.0, 0.0)
	bar.add_child(_timer_label)


func _make_label(
	font_size: int, alignment: HorizontalAlignment, text: String = ""
) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = alignment
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	return label


func _show_banner(text: String, duration: float) -> void:
	_banner_label.text = text
	_banner_label.visible = true
	if _banner_tween != null:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(duration)
	_banner_tween.tween_callback(_banner_label.hide)


func _on_player_spawned(ship: PlayerShip) -> void:
	var health: HealthComponent = ship.get_node("HealthComponent") as HealthComponent
	health.health_changed.connect(_on_health_changed)
	_on_health_changed(health.current_health, health.max_health)


func _on_health_changed(current: int, maximum: int) -> void:
	_health_bar.max_value = maximum
	_health_bar.value = current
	_health_value.text = "%d / %d" % [current, maximum]
	var ratio: float = float(current) / float(maxi(maximum, 1))
	var color: Color = GOOD_COLOR
	if ratio <= 0.25:
		color = DANGER_COLOR
	elif ratio <= 0.5:
		color = WARN_COLOR
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	_health_bar.add_theme_stylebox_override("fill", fill)


func _on_kills_changed(kills: int, required: int) -> void:
	if not _controller.is_objective_complete:
		_objective_label.text = "Destroy enemies: %d / %d" % [kills, required]


func _on_objective_completed() -> void:
	_waypoint.set_active(true)
	_show_banner("GATE OPEN - fly through the ring!", 4.0)


func _on_level_completed(time_seconds: float) -> void:
	_end_screen.show_level_complete(time_seconds)


func _on_player_died() -> void:
	_show_banner("SHIP DESTROYED", 3.0)
	await get_tree().create_timer(1.5).timeout
	_end_screen.show_game_over()


func _build_menu_button(root: Control) -> void:
	var button := Button.new()
	button.theme = UiTheme.create()
	button.text = "MENU"
	button.add_theme_font_size_override("font_size", 34)
	root.add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	button.offset_left = -202.0
	button.offset_right = -32.0
	button.offset_top = 150.0
	button.offset_bottom = 240.0
	button.pressed.connect(_end_screen.show_pause)


func _unhandled_input(event: InputEvent) -> void:if event.is_action_pressed("ui_cancel") and not _end_screen.visible:
	_end_screen.show_pause()
