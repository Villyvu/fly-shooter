class_name MoveInputComponent
extends Node
## Turns WASD / arrow keys into a direction on the ground, relative to where
## the camera looks. "Forward" always means "into the screen".
##
## The player asks "which way?" and does not care where the answer came from.
## Want gamepad sticks later? Add them to the input actions or change only
## this file.

## Usually the camera rig. Its facing decides what "forward" means.
## Leave empty for world axes (forward = -Z).
@export var reference: Node3D


## World-space direction on the XZ plane, length 0..1.
func get_direction() -> Vector3:
	var input := Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	var basis := reference.global_basis if reference else Basis.IDENTITY
	return to_world(input, basis)


## Pure maths, split out so it can be tested without input or a scene.
## input.x = right, input.y = back (that is how Input.get_vector() works).
static func to_world(input: Vector2, basis: Basis) -> Vector3:
	var forward := -basis.z
	forward.y = 0.0
	var right := basis.x
	right.y = 0.0
	var direction := right.normalized() * input.x - forward.normalized() * input.y
	return direction.limit_length(1.0)
