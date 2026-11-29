class_name EnemyStateMachine
extends Node

##Pattern: GDQuest, Finite State Machine in Godot 4
##https://www.gdquest.com/tutorial/godot/design-patterns/finite-state-machine/

signal state_changed(state_name: StringName)

@export var initial_state: EnemyState

var current_state: EnemyState

var _states: Dictionary = {}


func _ready() -> void:
	var owner_ship: EnemyShip = get_parent() as EnemyShip
	if owner_ship == null:
		push_error("EnemyStateMachine must be a direct child of an EnemyShip.")
		return
	for child in get_children():
		var state: EnemyState = child as EnemyState
		if state == null:
			continue
		state.enemy = owner_ship
		state.transition_requested.connect(change_state)
		_states[state.name] = state


##Called by EnemyShip once its steering is ready.
func start() -> void:
	if initial_state == null:
		push_error("EnemyStateMachine: Initial State is not assigned in the Inspector.")
		return
	change_state(initial_state.name)


func change_state(state_name: StringName) -> void:
	if not _states.has(state_name):
		push_warning("EnemyStateMachine: no state named '%s'." % state_name)
		return
	if current_state != null:
		current_state.exit()
	current_state = _states[state_name]
	current_state.enter()
	state_changed.emit(state_name)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)
