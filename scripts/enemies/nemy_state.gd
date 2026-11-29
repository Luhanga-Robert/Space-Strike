class_name EnemyState
extends Node

##GDQuest tutorial
##Finite State Machine in Godot 4
##https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/


signal transition_requested(state_name: StringName)

## Set by EnemyStateMachine before the first state is entered
var enemy: EnemyShip


##Called once when this state becomes active
func enter() -> void:
	pass


##Called once when this state stops being active
func exit() -> void:
	pass


##Called every physics frame while this state is active
func physics_update(_delta: float) -> void:
	pass
