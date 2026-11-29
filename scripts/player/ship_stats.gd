class_name ShipStats
extends Resource
##Describs the selected spaceship


@export var ship_name: String = "Ship"
@export var model_scene: PackedScene

@export var model_rotation_y_degrees: float = 0.0
@export var model_scale: float = 1.0

@export_group("Flight")
@export var max_speed: float = 50.0
@export var acceleration: float = 20.0
@export var yaw_speed_degrees: float = 70.0
@export var pitch_speed_degrees: float = 60.0

@export_group("Combat")
@export var max_health: int = 100
