class_name StateMachine
extends Node
## Generic finite state machine. Child nodes that extend State are its states.
##
## Each state lives in its own small script, so "what the player does while
## dashing" is in one file instead of tangled into a big if/else in player.gd.
## The owner calls physics_update() so it controls the order of updates.

signal state_changed(from: StringName, to: StringName)

@export var initial_state: State

var current_state: State
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child in get_children():
		if child is State:
			_states[StringName(child.name.to_lower())] = child
			child.transition_requested.connect(_on_transition_requested)
	# States usually read @onready variables of the owner, so wait for it.
	if owner and not owner.is_node_ready():
		await owner.ready
	current_state = initial_state if initial_state else _states.values().front()
	current_state.enter()


func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func _on_transition_requested(from: State, to: StringName) -> void:
	if from != current_state:
		return
	var next: State = _states.get(to)
	if next == null:
		push_warning("StateMachine: no state named '%s'" % to)
		return
	var previous := current_state
	previous.exit()
	current_state = next
	current_state.enter()
	state_changed.emit(StringName(previous.name), StringName(next.name))
