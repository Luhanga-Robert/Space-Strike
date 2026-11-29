class_name EnemyWander
extends GSAISteeringBehavior
## Uses the GDQuest Godot Steering AI Framework which provides
## GSAISteeringAgent, GSAIPriority, GSAIFollowPath and GSAIPursue
## https://github.com/GDQuest/godot-steering-ai-framework



var wander_distance: float = 80.0
var wander_radius: float = 30.0

var jitter_per_second: float = 2.5

var home_position: Vector3 = Vector3.ZERO
var leash_radius: float = 250.0
var forward_hint: Vector3 = Vector3.FORWARD
var step_delta: float = 0.016

var _offset: Vector3 = Vector3.FORWARD


func _init(steering_agent: GSAISteeringAgent) -> void:
	super._init(steering_agent)
	_offset = Vector3.FORWARD * wander_radius


func _calculate_steering(acceleration: GSAITargetAcceleration) -> void:
	var drift := Vector3(
		randf_range(-1.0, 1.0), randf_range(-0.5, 0.5), randf_range(-1.0, 1.0)
	)
	_offset += drift * jitter_per_second * wander_radius * step_delta
	_offset = _offset.normalized() * wander_radius

	var target: Vector3
	if agent.position.distance_to(home_position) > leash_radius:
		target = home_position
	else:
		var forward: Vector3 = forward_hint
		if agent.linear_velocity.length_squared() > 1.0:
			forward = agent.linear_velocity.normalized()
		target = agent.position + forward * wander_distance + _offset

	acceleration.linear = (target - agent.position).normalized() * agent.linear_acceleration_max
	acceleration.angular = 0.0
