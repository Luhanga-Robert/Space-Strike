class_name EnemyChaseState
extends EnemyState
## Chasing: the player is close enough to be hunted. Follow a navigation path
## to the player

##Gquest Tutorial
##https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/
const LOSE_RANGE_FACTOR: float = 1.3


func enter() -> void:
	enemy.has_facing_target = false
	enemy.reset_replan_timer()


func physics_update(delta: float) -> void:
	var distance: float = enemy.distance_to_player()
	if distance <= enemy.attack_range:
		transition_requested.emit(&"Attack")
		return
	if distance > enemy.detection_range * LOSE_RANGE_FACTOR:
		transition_requested.emit(&"Wander")
		return
	enemy.chase_with_navigation(delta)
