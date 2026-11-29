class_name PlayerShip
extends CharacterBody3D
##Player controlled spaceship: auto-throttle forward and steer
##shoot lasers with the "fire" action
## https://kidscancode.org/godot_recipes/3.x/3d/spaceship/index.html

signal destroyed

const MAX_PITCH_DEGREES: float = 80.0
const MAX_BANK_DEGREES: float = 35.0
const BANK_SMOOTHING: float = 6.0
const EXPLOSION_SOUND: AudioStream = preload("res://assets/audio/sfx_explosion_big.ogg")

@export var stats: ShipStats

var touch_steer: Vector2 = Vector2.ZERO
var current_speed: float = 0.0

var _yaw: float = 0.0
var _pitch: float = 0.0

@onready var _model_pivot: Node3D = $ModelPivot
@onready var _health: HealthComponent = $HealthComponent
@onready var _weapon: LaserWeapon = $LaserWeapon


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	if stats == null:
		push_error("PlayerShip: no ShipStats assigned in the Inspector")
		set_physics_process(false)
		return
	_yaw = rotation.y
	_pitch = rotation.x
	_apply_stats()
	_health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	var steer: Vector2 = _read_steer_input()
	_update_orientation(steer, delta)

	current_speed = move_toward(current_speed, stats.max_speed, stats.acceleration * delta)
	velocity = -global_transform.basis.z * current_speed
	move_and_slide()
	
	current_speed = minf(current_speed, velocity.length())

	_update_bank(steer, delta)

	if Input.is_action_pressed("fire"):
		_weapon.try_fire()


func _apply_stats() -> void:
	_health.max_health = stats.max_health
	_health.reset()
	for child in _model_pivot.get_children():
		child.queue_free()
	if stats.model_scene == null:
		push_warning("PlayerShip: '%s' has no model_scene." % stats.ship_name)
		return
	var model: Node3D = stats.model_scene.instantiate() as Node3D
	model.rotation_degrees.y = stats.model_rotation_y_degrees
	model.scale = Vector3.ONE * stats.model_scale
	_model_pivot.add_child(model)


func _read_steer_input() -> Vector2:
	var keyboard: Vector2 = Input.get_vector("steer_left", "steer_right", "steer_down", "steer_up")
	return (keyboard + touch_steer).limit_length(1.0)


func _update_orientation(steer: Vector2, delta: float) -> void:
	_yaw -= steer.x * deg_to_rad(stats.yaw_speed_degrees) * delta
	_pitch += steer.y * deg_to_rad(stats.pitch_speed_degrees) * delta
	var max_pitch: float = deg_to_rad(MAX_PITCH_DEGREES)
	_pitch = clampf(_pitch, -max_pitch, max_pitch)
	rotation = Vector3(_pitch, _yaw, 0.0)


func _update_bank(steer: Vector2, delta: float) -> void:
	var target_bank: float = -steer.x * deg_to_rad(MAX_BANK_DEGREES)
	var weight: float = clampf(BANK_SMOOTHING * delta, 0.0, 1.0)
	_model_pivot.rotation.z = lerp_angle(_model_pivot.rotation.z, target_bank, weight)

func _on_died() -> void:
	Effects.explosion(get_tree().current_scene, global_position, 1.8)
	AudioManager.play_sfx_3d(EXPLOSION_SOUND, global_position, 2.0)
	set_physics_process(false)
	collision_layer = 0
	hide()
	destroyed.emit()
