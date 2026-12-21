class_name HorizontalInputComponent
extends Node
## Turns keyboard and touch into one number: -1 (left) .. 1 (right).
##
## The player asks "which way?" and does not care where the answer came from.
## Want gamepad or tilt controls later? Change only this file.
## Mouse clicks count as touches (Project Settings > emulate_touch_from_mouse).

@export var body: Node2D
## How far (px) from the finger the ship reaches full speed. Smaller = snappier.
@export var touch_full_speed_distance: float = 40.0

var _touching := false
var _touch_x := 0.0


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_touching = event.pressed
		_touch_x = event.position.x
	elif event is InputEventScreenDrag:
		_touch_x = event.position.x


func get_axis() -> float:
	var keys := Input.get_axis(&"move_left", &"move_right")
	if keys != 0.0 or not _touching or body == null:
		return keys
	# Touch positions are in screen space; convert to the body's canvas space.
	var finger_x := (body.get_canvas_transform().affine_inverse() * Vector2(_touch_x, 0.0)).x
	return clampf((finger_x - body.global_position.x) / touch_full_speed_distance, -1.0, 1.0)
