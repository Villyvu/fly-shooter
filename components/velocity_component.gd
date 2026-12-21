class_name VelocityComponent
extends Node
## Smooth acceleration-based movement, shared by the player and enemies.
##
## "Who decides where to go" (keyboard input, AI) is kept separate from
## "how movement feels" (this component). Swap the brain, keep the body.
##
## In 3D the ground is the XZ plane and Y is up. Steering only ever changes the
## horizontal part of the velocity. The vertical part belongs to gravity and
## jumping, so a brain can never accidentally make something fly.

@export var max_speed: float = 5.0
@export var acceleration: float = 40.0
## Pulls the body down while it is in the air (m/s²). 0 = floats.
@export var gravity: float = 20.0

var velocity := Vector3.ZERO


## Steer toward `direction` (its Y is ignored, length is capped at 1).
func accelerate_in_direction(direction: Vector3, delta: float) -> void:
	var flat := Vector2(direction.x, direction.z).limit_length(1.0) * max_speed
	var current := Vector2(velocity.x, velocity.z).move_toward(flat, acceleration * delta)
	velocity.x = current.x
	velocity.z = current.y


func decelerate(delta: float) -> void:
	accelerate_in_direction(Vector3.ZERO, delta)


## Horizontal speed only, ignoring falling and jumping.
func get_ground_speed() -> float:
	return Vector2(velocity.x, velocity.z).length()


## Applies gravity and the velocity to a body, keeping whatever is left after
## collisions (so walking into a wall stops you instead of building up speed).
func move(body: CharacterBody3D, delta: float) -> void:
	if not body.is_on_floor():
		velocity.y -= gravity * delta
	body.velocity = velocity
	body.move_and_slide()
	velocity = body.velocity
