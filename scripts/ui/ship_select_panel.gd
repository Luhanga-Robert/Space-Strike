class_name ShipSelectPanel
extends Control
##Ship selection screen: a rotating 3D preview of the ship with its max speed


signal back_requested
signal ship_chosen

const PREVIEW_SIZE: Vector2 = Vector2(820.0, 620.0)

var _ships: Array[ShipStats] = []
var _index: int = 0
var _max_speed: float = 1.0
var _max_acceleration: float = 1.0
var _max_health: float = 1.0
var _preview_pivot: Node3D
var _current_model: Node3D
var _name_label: Label
var _speed_label: Label
var _acceleration_label: Label
var _health_label: Label
var _speed_bar: ProgressBar
var _acceleration_bar: ProgressBar
var _health_bar: ProgressBar


func setup(ships: Array[ShipStats]) -> void:
	_ships = ships
	for stats in ships:
		_max_speed = maxf(_max_speed, stats.max_speed)
		_max_acceleration = maxf(_max_acceleration, stats.acceleration)
		_max_health = maxf(_max_health, float(stats.max_health))
	_build()
	refresh()


func refresh() -> void:
	if GameState.selected_ship_stats != null:
		for i in _ships.size():
			if _ships[i].resource_path == GameState.selected_ship_stats.resource_path:
				_index = i
	_show_ship()


func _process(delta: float) -> void:
	if _preview_pivot != null:
		_preview_pivot.rotate_y(0.6 * delta)


func _build() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 20)
	center.add_child(column)

	var title := _make_label("SELECT SPACESHIP", 64)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 40)
	column.add_child(row)
	row.add_child(_build_preview())
	row.add_child(_build_stats_panel())

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 24)
	column.add_child(buttons)
	buttons.add_child(_make_button("<", Vector2(130.0, 100.0), _on_previous_pressed))
	buttons.add_child(_make_button("SELECT SHIP", Vector2(420.0, 100.0), _on_select_pressed))
	buttons.add_child(_make_button(">", Vector2(130.0, 100.0), _on_next_pressed))
	buttons.add_child(
		_make_button("BACK", Vector2(260.0, 100.0), func() -> void: back_requested.emit())
	)


func _build_preview() -> Control:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = PREVIEW_SIZE

	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	container.add_child(viewport)

	var camera := Camera3D.new()
	camera.position = Vector3(0.0, 3.5, 14.0)
	camera.rotation_degrees = Vector3(-14.0, 0.0, 0.0)
	viewport.add_child(camera)

	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-40.0, 35.0, 0.0)
	viewport.add_child(light)

	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.7, 0.75, 0.9)
	environment.ambient_light_energy = 0.8
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	viewport.add_child(world_environment)

	_preview_pivot = Node3D.new()
	viewport.add_child(_preview_pivot)
	return container


func _build_stats_panel() -> Control:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(620.0, 0.0)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	_name_label = _make_label("", 56)
	box.add_child(_name_label)

	_speed_label = _make_label("", 34)
	box.add_child(_speed_label)
	_speed_bar = _make_bar()
	box.add_child(_speed_bar)

	_acceleration_label = _make_label("", 34)
	box.add_child(_acceleration_label)
	_acceleration_bar = _make_bar()
	box.add_child(_acceleration_bar)

	_health_label = _make_label("", 34)
	box.add_child(_health_label)
	_health_bar = _make_bar()
	box.add_child(_health_bar)
	return panel


func _make_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _make_bar() -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(0.0, 28.0)
	bar.show_percentage = false
	return bar


func _make_button(text: String, minimum_size: Vector2, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = minimum_size
	button.add_theme_font_size_override("font_size", 38)
	button.pressed.connect(action)
	return button


func _show_ship() -> void:
	if _ships.is_empty():
		return
	var stats: ShipStats = _ships[_index]

	if _current_model != null:
		_current_model.queue_free()
		_current_model = null
	if stats.model_scene != null:
		_current_model = stats.model_scene.instantiate() as Node3D
		_current_model.rotation_degrees.y = stats.model_rotation_y_degrees
		_current_model.scale = Vector3.ONE * stats.model_scale
		_preview_pivot.add_child(_current_model)

	var is_current: bool = (
		GameState.selected_ship_stats != null
		and stats.resource_path == GameState.selected_ship_stats.resource_path
	)
	_name_label.text = stats.ship_name + ("  (selected)" if is_current else "")
	_speed_label.text = "Max speed: %d m/s" % int(stats.max_speed)
	_speed_bar.max_value = _max_speed
	_speed_bar.value = stats.max_speed
	_acceleration_label.text = "Acceleration: %d m/s²" % int(stats.acceleration)
	_acceleration_bar.max_value = _max_acceleration
	_acceleration_bar.value = stats.acceleration
	_health_label.text = "Hull: %d" % stats.max_health
	_health_bar.max_value = _max_health
	_health_bar.value = float(stats.max_health)


func _on_previous_pressed() -> void:
	_index = posmod(_index - 1, _ships.size())
	_show_ship()


func _on_next_pressed() -> void:
	_index = posmod(_index + 1, _ships.size())
	_show_ship()


func _on_select_pressed() -> void:
	GameState.selected_ship_stats = _ships[_index]
	ship_chosen.emit()
