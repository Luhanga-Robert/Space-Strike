class_name TouchControls
extends CanvasLayer
##On-screen touch controls:steer and FIRE button when the game is running


const PAD_TEXTURE: Texture2D = preload("res://assets/ui/joystick_circle_pad_a.png")
const NUB_TEXTURE: Texture2D = preload("res://assets/ui/joystick_circle_nub_a.png")
const BUTTON_TEXTURE: Texture2D = preload("res://assets/ui/button_circle.png")
const FIRE_ICON: Texture2D = preload("res://assets/ui/icon_fire.png")
const JOYSTICK_CENTER: Vector2 = Vector2(300.0, 790.0)
const FIRE_CENTER: Vector2 = Vector2(1620.0, 810.0)
const FIRE_DIAMETER: float = 240.0
const HINT_SECONDS: float = 8.0
const SHOW_FPS: bool = false

var _ship: PlayerShip
var _fps_label: Label


func setup(controller: LevelController) -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	controller.player_spawned.connect(_on_player_spawned)


func _process(_delta: float) -> void:
	if _fps_label != null:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()


func _exit_tree() -> void:
	Input.action_release("fire")


func _build() -> void:
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var joystick := SteeringJoystick.new()
	joystick.pad_texture = PAD_TEXTURE
	joystick.nub_texture = NUB_TEXTURE
	root.add_child(joystick)
	joystick.position = JOYSTICK_CENTER - Vector2(joystick.pad_diameter, joystick.pad_diameter) * 0.5
	joystick.output_changed.connect(_on_steer_changed)

	root.add_child(_make_hint("STEER", JOYSTICK_CENTER + Vector2(0.0, 200.0), 34))
	root.add_child(_make_hint("FIRE", FIRE_CENTER + Vector2(0.0, 160.0), 34))
	_build_fire_button()
	_build_intro_hint(root)

	if SHOW_FPS:
		_fps_label = _make_hint("FPS: --", Vector2(180.0, 170.0), 26)
		_fps_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
		root.add_child(_fps_label)


func _build_fire_button() -> void:
	var button := TouchScreenButton.new()
	button.texture_normal = BUTTON_TEXTURE
	button.action = "fire"
	var button_scale: float = FIRE_DIAMETER / float(BUTTON_TEXTURE.get_width())
	button.scale = Vector2(button_scale, button_scale)
	button.position = FIRE_CENTER - Vector2(FIRE_DIAMETER, FIRE_DIAMETER) * 0.5
	button.modulate = Color(1.0, 1.0, 1.0, 0.85)

	var icon := Sprite2D.new()
	icon.texture = FIRE_ICON
	icon.position = BUTTON_TEXTURE.get_size() * 0.5
	icon.scale = Vector2(0.7, 0.7)
	button.add_child(icon)

	button.pressed.connect(func() -> void: button.modulate = Color(0.6, 0.85, 1.0))
	button.released.connect(func() -> void: button.modulate = Color(1.0, 1.0, 1.0, 0.85))
	add_child(button)


func _build_intro_hint(root: Control) -> void:
	var hint := _make_hint(
		"Drag the left stick to steer  -  hold the right button to fire", Vector2(960.0, 960.0), 38
	)
	hint.custom_minimum_size = Vector2(1400.0, 0.0)
	hint.position = Vector2(960.0, 960.0) - Vector2(700.0, 20.0)
	root.add_child(hint)

	var tween := create_tween()
	tween.tween_interval(HINT_SECONDS - 1.0)
	tween.tween_property(hint, "modulate:a", 0.0, 1.0)
	tween.tween_callback(hint.queue_free)


func _make_hint(text: String, center: Vector2, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(300.0, 0.0)
	label.position = center - Vector2(150.0, 20.0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 8)
	return label


func _on_player_spawned(ship: PlayerShip) -> void:
	_ship = ship


func _on_steer_changed(value: Vector2) -> void:
	if _ship != null and is_instance_valid(_ship):
		_ship.touch_steer = value
