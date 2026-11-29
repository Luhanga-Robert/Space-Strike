class_name EnemyAttackState
extends EnemyState
## Attacking: the player is close enough to be shot. Face the player (leading
## the shot)

##Gquest Turioal
##https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/

const LASER_SPEED: float = 250.0

const BREAK_OFF_FACTOR: float = 1.2

const FIRE_CONE_DEGREES: float = 8.0

var _weapon: LaserWeapon


func enter() -> void:
	_weapon = enemy.get_node_or_null("LaserWeapon") as LaserWeapon
	enemy.has_facing_target = true
	_aim_at_player(enemy.distance_to_player())


func exit() -> void:
	enemy.has_facing_target = false


func physics_update(_delta: float) -> void:
	var distance: float = enemy.distance_to_player()
	if distance > enemy.attack_range * BREAK_OFF_FACTOR:
		transition_requested.emit(&"Chase")
		return
	_aim_at_player(distance)
	if distance > enemy.attack_standoff:
		enemy.steering.pursue()
	else:
		enemy.steering.wander()
	_try_fire()


func _aim_at_player(distance: float) -> void:
	if enemy.player == null or not is_finite(distance):
		return
	var lead_time: float = distance / LASER_SPEED
	enemy.facing_target = enemy.player.global_position + enemy.player.velocity * lead_time


func _try_fire() -> void:
	if _weapon == null:
		return
	var forward: Vector3 = -enemy.global_transform.basis.z
	var to_target: Vector3 = (enemy.facing_target - enemy.global_position).normalized()
	if forward.dot(to_target) >= cos(deg_to_rad(FIRE_CONE_DEGREES)):
		_weapon.try_fire()
