class_name WaypointMarker
extends Control
##markers for level destination

@export var target: Node3D
@export var edge_margin: float = 70.0
@export var locked_color: Color = Color(0.7, 0.7, 0.75, 0.85)
@export var active_color: Color = Color(0.3, 1.0, 0.45, 1.0)

var _color: Color = Color(0.7, 0.7, 0.75, 0.85)
var _marker: Control
var _label: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_color = locked_color

	_marker = Control.new()
	_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marker.custom_minimum_size = Vector2(60.0, 60.0)
	_marker.size = Vector2(60.0, 60.0)
	_marker.draw.connect(_draw_marker)
	add_child(_marker)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.custom_minimum_size = Vector2(260.0, 0.0)
	_label.position = Vector2(-100.0, 62.0)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.add_theme_font_size_override("font_size", 24)
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 6)
	_marker.add_child(_label)


func set_active(value: bool) -> void:
	_color = active_color if value else locked_color
	_marker.queue_redraw()


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null or target == null or _marker == null:
		return
	var world_position: Vector3 = target.global_position
	var view_size: Vector2 = get_viewport_rect().size
	var screen_position: Vector2 = camera.unproject_position(world_position)
	var is_behind: bool = camera.is_position_behind(world_position)
	var safe_area := Rect2(Vector2.ZERO, view_size).grow(-edge_margin)
	if is_behind or not safe_area.has_point(screen_position):
		screen_position = _pin_to_edge(screen_position, is_behind, view_size)
	_marker.position = screen_position - _marker.size * 0.5
	var distance: int = int(camera.global_position.distance_to(world_position))
	_label.text = "DESTINATION\n%d m" % distance


func _draw_marker() -> void:
	var center: Vector2 = _marker.size * 0.5
	var points := PackedVector2Array([
		center + Vector2(0.0, -26.0),
		center + Vector2(26.0, 0.0),
		center + Vector2(0.0, 26.0),
		center + Vector2(-26.0, 0.0),
	])
	_marker.draw_colored_polygon(points, Color(_color, 0.35))
	var outline := PackedVector2Array([points[0], points[1], points[2], points[3], points[0]])
	_marker.draw_polyline(outline, _color, 4.0)


func _pin_to_edge(screen_position: Vector2, is_behind: bool, view_size: Vector2) -> Vector2:
	var center: Vector2 = view_size * 0.5
	var direction: Vector2 = screen_position - center
	if is_behind:
		direction = -direction
	if direction.length_squared() < 1.0:
		direction = Vector2.UP
	var half: Vector2 = center - Vector2(edge_margin, edge_margin)
	var scale_x: float = half.x / absf(direction.x) if absf(direction.x) > 0.001 else INF
	var scale_y: float = half.y / absf(direction.y) if absf(direction.y) > 0.001 else INF
	return center + direction * minf(scale_x, scale_y)
