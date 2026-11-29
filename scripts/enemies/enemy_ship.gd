class_name EnemyShip
extends CharacterBody3D
##Pathfinding uses the Godot Flight Navigation 3D plugin
##https://github.com/RevolNoom/godot_flight_navigation_3d

signal destroyed(enemy: EnemyShip)

const FACING_UP_LIMIT: float = 0.98
const EXPLOSION_SOUND: AudioStream = preload("res://assets/audio/sfx_explosion.ogg")
const EXPLOSION_BIG_SOUND: AudioStream = preload("res://assets/audio/sfx_explosion_big.ogg")
const PATH_REQUEST_GAP_MS: int = 400
const STATE_COLORS: Dictionary = {
	&"Wander": Color.WHITE,
	&"Chase": Color.YELLOW,
	&"Attack": Color.RED,
}

@export var stats: ShipStats

@export var steering_accel_multiplier: float = 4.0
@export var turn_smoothing: float = 6.0
@export var min_speed: float = 10.0

@export var replan_interval: float = 0.75

@export_group("AI")
##The player is chased when closer than this
@export var detection_range: float = 400.0
##The player is attacked when closer than this
@export var attack_range: float = 150.0

@export var attack_standoff: float = 90.0

@export var show_state_label: bool = true

var steering: EnemySteering
var player: PlayerShip
var navigation: FlightNavigation3D

var has_facing_target: bool = false
var facing_target: Vector3 = Vector3.ZERO

var _player_agent: GSAISteeringAgent = GSAISteeringAgent.new()
var _replan_timer: float = 0.0
static var _next_path_time_ms: int = 0
var _state_machine: EnemyStateMachine
var _state_label: Label3D

@onready var _model_pivot: Node3D = $ModelPivot
@onready var health: HealthComponent = $HealthComponent


func setup(target_player: PlayerShip, flight_navigation: FlightNavigation3D) -> void:
	player = target_player
	navigation = flight_navigation


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	add_to_group("enemies")
	if stats == null:
		push_error("EnemyShip: no ShipStats assigned in the Inspector.")
		set_physics_process(false)
		return
	_apply_stats()
	steering = EnemySteering.new(
		self, stats.max_speed, stats.acceleration * steering_accel_multiplier, _player_agent
	)
	steering.min_speed = min_speed
	steering.wander()
	health.died.connect(_on_died)

	if show_state_label:
		_create_state_label()
	_state_machine = get_node_or_null("StateMachine") as EnemyStateMachine
	if _state_machine != null:
		_state_machine.state_changed.connect(_on_state_changed)
		_state_machine.start()


func _physics_process(delta: float) -> void:
	_update_player_agent()
	steering.update_velocity(delta)
	move_and_slide()
	_update_facing(delta)


##Distance to the player
func distance_to_player() -> float:
	if player == null or not is_instance_valid(player):
		return INF
	if not player.is_physics_processing():
		return INF
	return global_position.distance_to(player.global_position)


func reset_replan_timer() -> void:
	_replan_timer = 0.0

func chase_with_navigation(delta: float) -> void:
	_replan_timer -= delta
	if _replan_timer > 0.0:
		return
	_replan_timer = replan_interval * randf_range(0.8, 1.2)
	if player == null or not is_instance_valid(player) or navigation == null:
		steering.pursue()
		return
	if _has_clear_line_to_player():
		steering.pursue()
		return
	var now_ms: int = Time.get_ticks_msec()
	if now_ms < _next_path_time_ms:
		_replan_timer = 0.1
		return
	_next_path_time_ms = now_ms + PATH_REQUEST_GAP_MS
	var points: PackedVector3Array = navigation.find_path(global_position, player.global_position)
	if points.is_empty():
		steering.pursue()
	else:
		steering.follow_path(points, player.global_position)


func _apply_stats() -> void:
	health.max_health = stats.max_health
	health.reset()
	for child in _model_pivot.get_children():
		child.queue_free()
	if stats.model_scene == null:
		push_warning("EnemyShip: '%s' has no model_scene." % stats.ship_name)
		return
	var model: Node3D = stats.model_scene.instantiate() as Node3D
	model.rotation_degrees.y = stats.model_rotation_y_degrees
	model.scale = Vector3.ONE * stats.model_scale
	_model_pivot.add_child(model)


func _create_state_label() -> void:
	_state_label = Label3D.new()
	_state_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_state_label.no_depth_test = true
	_state_label.font_size = 64
	_state_label.pixel_size = 0.08
	_state_label.outline_size = 12
	_state_label.position = Vector3(0.0, 7.0, 0.0)
	add_child(_state_label)


func _on_state_changed(state_name: StringName) -> void:
	if _state_label == null:
		return
	_state_label.text = String(state_name)
	_state_label.modulate = STATE_COLORS.get(state_name, Color.WHITE)


func _update_player_agent() -> void:
	if player == null or not is_instance_valid(player):
		return
	_player_agent.position = player.global_position
	_player_agent.linear_velocity = player.velocity


func _update_facing(delta: float) -> void:
	var direction: Vector3 = velocity
	if has_facing_target:
		direction = facing_target - global_position
	if direction.length_squared() < 1.0:
		return
	direction = direction.normalized()
	var up: Vector3 = Vector3.UP
	if absf(direction.dot(Vector3.UP)) > FACING_UP_LIMIT:
		up = Vector3.FORWARD
	var target_basis: Basis = Basis.looking_at(direction, up)
	var weight: float = 1.0 - exp(-turn_smoothing * delta)
	global_basis = global_basis.slerp(target_basis, weight)


func _on_died() -> void:
	var blast_size: float = 0.7 + float(stats.max_health) / 100.0
	var sound: AudioStream = EXPLOSION_BIG_SOUND if stats.max_health > 80 else EXPLOSION_SOUND
	Effects.explosion(get_tree().current_scene, global_position, blast_size)
	AudioManager.play_sfx_3d(sound, global_position)
	destroyed.emit(self)
	queue_free()

func _has_clear_line_to_player() -> bool:
	var query := PhysicsRayQueryParameters3D.create(
   		global_position, player.global_position, 1, [get_rid()]
   	)
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()
