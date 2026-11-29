class_name LaserWeapon
extends Node3D

##Fires LaserBolt projectiles
## https://kidscancode.org/godot_recipes/3.x/3d/3d_shooting/index.html


@export var laser_scene: PackedScene
@export var damage: int = 10
@export var shots_per_second: float = 6.0
@export var laser_color: Color = Color(0.2, 0.9, 1.0)
@export var fire_sound: AudioStream = preload("res://assets/audio/sfx_laser_player.ogg")
@export var fire_volume_db: float = -6.0

@export_flags_3d_physics var projectile_layer: int = 8

@export_flags_3d_physics var projectile_mask: int = 5
@export var aim_at_screen_center: bool = false
@export var aim_distance: float = 250.0

var _cooldown: float = 0.0
var _muzzles: Array[Marker3D] = []


func _ready() -> void:
	for child in get_children():
		if child is Marker3D:
			_muzzles.append(child as Marker3D)
	if _muzzles.is_empty():
		push_warning("LaserWeapon '%s' has no Marker3D muzzle children." % name)


func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


##Returns true if a volley was fired and false while cooling down
func try_fire() -> bool:
	if _cooldown > 0.0 or laser_scene == null or _muzzles.is_empty():
		return false
	_cooldown = 1.0 / maxf(shots_per_second, 0.1)
	var world: Node = get_tree().current_scene
	for muzzle in _muzzles:
		_spawn_laser(muzzle)
		Effects.muzzle_flash(world, muzzle.global_position, laser_color)
	AudioManager.play_sfx_3d(fire_sound, global_position, fire_volume_db)
	return true


func _spawn_laser(muzzle: Marker3D) -> void:
	var laser: LaserBolt = laser_scene.instantiate() as LaserBolt
	laser.setup(damage, laser_color, projectile_layer, projectile_mask)
	get_tree().current_scene.add_child(laser)
	laser.global_transform = muzzle.global_transform
	if aim_at_screen_center:
		var aim_point: Vector3 = _get_aim_point()
		if aim_point.distance_to(laser.global_position) > 1.0:
			laser.look_at(aim_point)


func _get_aim_point() -> Vector3:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return global_position - global_transform.basis.z * aim_distance
	var screen_center: Vector2 = get_viewport().get_visible_rect().size * 0.5
	return camera.project_position(screen_center, aim_distance)
