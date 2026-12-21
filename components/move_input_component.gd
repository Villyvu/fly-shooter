class_name MoveInputComponent
extends Node
## Turns keyboard and touch into one direction vector (length 0..1).
##
## The player asks "which way?" and does not care where the answer came from.
## Want gamepad or tilt controls later? Change only this file.
## Mouse clicks count as touches (Project Settings > emulate_touch_from_mouse).
##
## Touch: the ship flies toward a point a little ABOVE your finger, so your
## finger never covers the ship.

@export var body: Node2D
## How far (px) from the target point the ship reaches full speed. Smaller = snappier.
@export var touch_full_speed_distance: float = 40.0
## The ship aims for this offset from the finger (negative y = above it).
@export var touch_offset := Vector2(0, -90)

var _touching := false
var _touch_position := Vector2.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touching = event.pressed
		_touch_position = event.position
	elif event is InputEventScreenDrag:
		_touch_position = event.position


func get_direction() -> Vector2:
	var keys := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if keys != Vector2.ZERO or not _touching or body == null:
		return keys
	# Touch positions are in screen space; convert to the body's canvas space.
	var finger := body.get_canvas_transform().affine_inverse() * _touch_position
	var to_target := finger + touch_offset - body.global_position
	return (to_target / touch_full_speed_distance).limit_length(1.0)
