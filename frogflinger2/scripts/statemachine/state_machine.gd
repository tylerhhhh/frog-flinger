class_name StateMachine
extends Node

signal state_changed(new_state:State)

@export var initial_state: State
var previous_state: State
var current_state: State
var _pending: State

func _ready() -> void:
	for child in get_children():
		if child is State:
			child.machine = self
			child.character = owner
	current_state = initial_state
	current_state.enter()

func physics_update(delta:float) -> void:
	if _pending:
		_swap(_pending)
		_pending = null
	current_state.physics_update(delta)

func request_transition(state:State) -> void:
	if state == null:
		push_warning("Transition requested with no state assigned: " + owner.name)
		return
	_pending = state

func _swap(to:State) -> void:
	previous_state = current_state
	current_state.exit()
	current_state = to
	current_state.enter()
	state_changed.emit(to)
