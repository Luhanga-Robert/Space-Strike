class_name EnemyMarkers
extends Control
##Enemy markers

@export var icon_texture: Texture2D
@export var icon_size: Vector2 = Vector2(48.0, 48.0)
@export var icon_color: Color = Color(1.0, 0.25, 0.2)
@export var edge_margin: float = 56.0
@export var height_offset: float = 8.0

var _icons: Dictionary = {}


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return
	_sync_icons()
	for key in _icons.keys():
		_update_icon(camera, key as EnemyShip, _icons[key] as Control)


func _sync_icons() -> void:
	for node in get_tree().get_nodes_in_group("enemies"):
		var enemy := node as EnemyShip
		if enemy != null and not _icons.has(enemy):
			_icons[enemy] = _create_icon()
	for key in _icons.keys():
		if not is_instance_valid(key):
			(_icons[key] as Control).queue_free()
			_icons.erase(key)


func _create_icon() -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.size = icon_size

	var texture_rect := TextureRect.new()
	texture_rect.texture = icon_texture
	texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	texture_rect.size = icon_size
	texture_rect.modulate = icon_color
	texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(texture_rect)

	var label := Label.new()
	label.name = "DistanceLabel"
	label.position = Vector2(-24.0, icon_size.y)
	label.size = Vector2(icon_size.x + 48.0, 24.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(label)

	add_child(holder)
	return holder


func _update_icon(camera: Camera3D, enemy: EnemyShip, holder: Control) -> void:
	var world_position: Vector3 = enemy.global_position + Vector3.UP * height_offset
	var view_size: Vector2 = get_viewport_rect().size
	var screen_position: Vector2 = camera.unproject_position(world_position)
	var is_behind: bool = camera.is_position_behind(world_position)
	var inside_screen: bool = (
		not is_behind and Rect2(Vector2.ZERO, view_size).has_point(screen_position)
	)
	if not inside_screen:
		screen_position = _pin_to_edge(screen_position, is_behind, view_size)
	holder.position = screen_position - icon_size * 0.5

	var label := holder.get_node("DistanceLabel") as Label
	label.text = "%d m" % int(camera.global_position.distance_to(enemy.global_position))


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
