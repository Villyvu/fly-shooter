class_name VelocityComponent
extends Node
## Smooth acceleration-based movement, shared by the player and enemies.
##
## "Who decides where to go" (keyboard input, AI) is kept separate from
## "how movement feels" (this component). Swap the brain, keep the body.

@export var max_speed: float = 200.0
@export var acceleration: float = 1500.0

var velocity := Vector2.ZERO


func accelerate_in_direction(direction: Vector2, delta: float) -> void:
	var target := direction.limit_length(1.0) * max_speed
	velocity = velocity.move_toward(target, acceleration * delta)


func decelerate(delta: float) -> void:
	accelerate_in_direction(Vector2.ZERO, delta)


## Applies the velocity to a body and keeps whatever is left after collisions.
func move(body: CharacterBody2D) -> void:
	body.velocity = velocity
	body.move_and_slide()
	velocity = body.velocity
