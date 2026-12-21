class_name State
extends Node
## Base class for one state of a StateMachine. Override the methods you need.
##
## A state never switches itself. It asks the machine with request(), so the
## machine stays the single place that knows which state is active.

signal transition_requested(from: State, to: StringName)


## Called when the machine switches to this state.
func enter() -> void:
	pass


## Called when the machine leaves this state.
func exit() -> void:
	pass


## Called every physics frame while this state is active.
func physics_update(_delta: float) -> void:
	pass


## Ask the machine to switch to the state named `to_state` (lowercase node name).
func request(to_state: StringName) -> void:
	transition_requested.emit(self, to_state)
