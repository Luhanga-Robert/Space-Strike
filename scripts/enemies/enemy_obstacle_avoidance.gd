class_name EnemyObstacleAvoidance
extends GSAISteeringBehavior
## Uses the GDQuest Godot Steering AI Framework which provides
## GSAISteeringAgent, GSAIPriority, GSAIFollowPath and GSAIPursue
## https://github.com/GDQuest/godot-steering-ai-framework



var body: CharacterBody3D

var collision_mask: int = 1
var look_ahead_time: float = 1.5
var min_look_ahead: float = 60.0


func _init(steering_agent: GSAISteeringAgent, owner_body: CharacterBody3D) -> void:
	super._init(steering_agent)
	body = owner_body


func _calculate_steering(acceleration: GSAITargetAcceleration) -> void:
	acceleration.set_zero()
	var direction: Vector3 = -body.global_transform.basis.z
	var speed: float = agent.linear_velocity.length()
	if speed > 1.0:
		direction = agent.linear_velocity / speed

	var distance: float = maxf(speed * look_ahead_time, min_look_ahead)
	var query := PhysicsRayQueryParameters3D.create(
		agent.position,
		agent.position + direction * distance,
		collision_mask,
		[body.get_rid()]
	)
	var hit: Dictionary = body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return

	var normal: Vector3 = hit["normal"]
	var hit_distance: float = agent.position.distance_to(hit["position"])
	var urgency: float = 1.0 - clampf(hit_distance / distance, 0.0, 1.0)
	var side: Vector3 = direction.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	var avoid_direction: Vector3 = (normal + side.normalized() * 0.6).normalized()
	acceleration.linear = avoid_direction * agent.linear_acceleration_max * (0.5 + urgency)
