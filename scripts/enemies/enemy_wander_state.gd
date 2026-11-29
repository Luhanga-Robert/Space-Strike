class_name EnemyWanderState
extends EnemyState
## Wandering: the player is far away. Meander around the home area
##Gquest Tutorial
##https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/


func enter() -> void:
	enemy.has_facing_target = false
	enemy.steering.wander()


func physics_update(_delta: float) -> void:
	if enemy.distance_to_player() <= enemy.detection_range:
		transition_requested.emit(&"Chase")
