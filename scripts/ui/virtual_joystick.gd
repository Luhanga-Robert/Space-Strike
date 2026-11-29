class_name SteeringJoystick
extends Control

##touch events on the screens

##Godot docs "Using InputEvent"
##https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html

signal output_changed(value: Vector2)

@export var pad_texture: Texture2D
@export var nub_texture: Texture2D
@export var pad_diameter: float = 320.0
@export var nub_diameter: float = 140.0
@export var dead_zone: float = 0.12

var output: Vector2 = Vector2.ZERO

var _touch_index: int = -1
var _use_touch: bool = DisplayServer.is_touchscreen_available()
var _nub: TextureRect


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(pad_diameter, pad_diameter)
	size = custom_minimum_size
	add_child(_make_texture_rect(pad_texture, pad_diameter))
	_nub = _make_texture_rect(nub_texture, nub_diameter)
	add_child(_nub)
	_center_nub()


func _input(event: InputEvent) -> void:
	if _use_touch:
		_handle_touch_event(event)
	else:
		_handle_mouse_event(event)


func _handle_touch_event(event: InputEvent) -> void:
	var touch := event as InputEventScreenTouch
	if touch != null:
		if touch.pressed and _touch_index == -1 and _is_in_start_area(touch.position):
			_touch_index = touch.index
			_update_from(touch.position)
		elif not touch.pressed and touch.index == _touch_index:
			_release()
		return
	var drag := event as InputEventScreenDrag
	if drag != null and drag.index == _touch_index:
		_update_from(drag.position)


func _handle_mouse_event(event: InputEvent) -> void:
	var button := event as InputEventMouseButton
	if button != null and button.button_index == MOUSE_BUTTON_LEFT:
		if button.pressed and _touch_index == -1 and _is_in_start_area(button.position):
			_touch_index = 0
			_update_from(button.position)
		elif not button.pressed and _touch_index == 0:
			_release()
		return
	var motion := event as InputEventMouseMotion
	if motion != null and _touch_index == 0:
		_update_from(motion.position)


func _to_local(screen_position: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * screen_position


func _is_in_start_area(screen_position: Vector2) -> bool:
	return _to_local(screen_position).distance_to(size * 0.5) <= pad_diameter * 0.9


func _update_from(screen_position: Vector2) -> void:
	var offset: Vector2 = _to_local(screen_position) - size * 0.5
	var max_radius: float = pad_diameter * 0.5
	var strength: float = minf(offset.length() / max_radius, 1.0)
	var direction: Vector2 = offset.normalized()
	_nub.position = (size - _nub.size) * 0.5 + direction * strength * max_radius * 0.6

	var new_output := Vector2.ZERO
	if strength > dead_zone:
		var scaled: float = (strength - dead_zone) / (1.0 - dead_zone)
		new_output = Vector2(direction.x, -direction.y) * scaled
	_set_output(new_output)


func _release() -> void:
	_touch_index = -1
	_center_nub()
	_set_output(Vector2.ZERO)


func _center_nub() -> void:
	_nub.position = (size - _nub.size) * 0.5


func _set_output(new_output: Vector2) -> void:
	if new_output == output:
		return
	output = new_output
	output_changed.emit(output)


func _make_texture_rect(texture: Texture2D, diameter: float) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.size = Vector2(diameter, diameter)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate = Color(1.0, 1.0, 1.0, 0.85)
	return rect
