class_name EnemySteering
extends RefCounted
## Uses the GDQuest Godot Steering AI Framework which provides
## GSAISteeringAgent, GSAIPriority, GSAIFollowPath and GSAIPursue
## https://github.com/GDQuest/godot-steering-ai-framework

enum Mode { IDLE, WANDER, FOLLOW_PATH, PURSUE }

var agent: GSAISteeringAgent = GSAISteeringAgent.new()
var mode: Mode = Mode.IDLE
var min_speed: float = 0.0

var _body: CharacterBody3D
var _wander: EnemyWander
var _follow_path: GSAIFollowPath
var _pursue: GSAIPursue
var _avoid: EnemyObstacleAvoidance
var _wander_priority: GSAIPriority
var _path_priority: GSAIPriority
var _pursue_priority: GSAIPriority
var _active: GSAISteeringBehavior
var _accel: GSAITargetAcceleration = GSAITargetAcceleration.new()


func _init(
	body: CharacterBody3D,
	max_speed: float,
	max_acceleration: float,
	target_agent: GSAISteeringAgent
) -> void:
	_body = body
	agent.linear_speed_max = max_speed
	agent.linear_acceleration_max = max_acceleration
	agent.bounding_radius = 4.0
	agent.position = body.global_position

	_avoid = EnemyObstacleAvoidance.new(agent, body)
	_wander = EnemyWander.new(agent)
	_wander.home_position = body.global_position
	_pursue = GSAIPursue.new(agent, target_agent, 1.5)
	_wander_priority = _make_priority(_wander)
	_pursue_priority = _make_priority(_pursue)


func wander() -> void:
	_set_mode(Mode.WANDER)


func pursue() -> void:
	_set_mode(Mode.PURSUE)


func stop() -> void:
	_set_mode(Mode.IDLE)

func follow_path(points: PackedVector3Array, final_position: Vector3) -> void:
	var waypoints: Array = [agent.position]
	for point in points:
		if point.distance_to(waypoints.back()) > 1.0:
			waypoints.append(point)
	if final_position.distance_to(waypoints.back()) > 1.0:
		waypoints.append(final_position)
	if waypoints.size() < 2:
		return

	var path := GSAIPath.new(waypoints, true)
	if _follow_path == null:
		_follow_path = GSAIFollowPath.new(agent, path, 30.0, 0.0)
		_follow_path.is_arrive_enabled = false
		_follow_path.arrival_tolerance = 5.0
		_follow_path.deceleration_radius = 30.0
		_path_priority = _make_priority(_follow_path)
	else:
		_follow_path.path = path
	_set_mode(Mode.FOLLOW_PATH)


func update_velocity(delta: float) -> void:
	agent.position = _body.global_position
	agent.linear_velocity = _body.velocity
	if _active == null:
		return

	_wander.step_delta = delta
	_wander.forward_hint = -_body.global_transform.basis.z
	_active.calculate_steering(_accel)

	var new_velocity: Vector3 = GSAIUtils.clampedv3(
		_body.velocity + _accel.linear * delta, agent.linear_speed_max
	)
	if new_velocity.length() < min_speed:
		new_velocity = -_body.global_transform.basis.z * min_speed
	_body.velocity = new_velocity


func _make_priority(main_behavior: GSAISteeringBehavior) -> GSAIPriority:
	var priority := GSAIPriority.new(agent)
	priority.add(_avoid)
	priority.add(main_behavior)
	return priority


func _set_mode(new_mode: Mode) -> void:
	mode = new_mode
	match mode:
		Mode.WANDER:
			_active = _wander_priority
		Mode.FOLLOW_PATH:
			_active = _path_priority
		Mode.PURSUE:
			_active = _pursue_priority
		_:
			_active = null
