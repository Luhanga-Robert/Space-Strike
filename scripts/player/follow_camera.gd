class_name FollowCamera
extends Camera3D
##camera following the player ship


@export var target: Node3D
@export var offset: Vector3 = Vector3(0.0, 4.0, 16.0)
@export var look_ahead: float = 25.0
@export var position_smoothing: float = 8.0
@export var rotation_smoothing: float = 10.0


func _ready() -> void:
	fov = 70.0
	far = 4000.0
	snap_to_target()


func snap_to_target() -> void:
	if target == null:
		return
	global_position = target.global_transform * offset
	global_basis = _desired_basis()


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var move_weight: float = 1.0 - exp(-position_smoothing * delta)
	var turn_weight: float = 1.0 - exp(-rotation_smoothing * delta)
	var desired_position: Vector3 = target.global_transform * offset
	global_position = global_position.lerp(desired_position, move_weight)
	global_basis = global_basis.slerp(_desired_basis(), turn_weight)


func _desired_basis() -> Basis:
	var look_point: Vector3 = target.global_transform * Vector3(0.0, 0.0, -look_ahead)
	var up: Vector3 = target.global_transform.basis.y
	return global_transform.looking_at(look_point, up).basis
