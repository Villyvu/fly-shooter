class_name ThirdPersonCamera
extends Node3D
## An over-the-shoulder camera rig: mouse turns it, a SpringArm3D keeps it
## from clipping into walls, and it can tell you what is under the crosshair.
##
##   ThirdPersonCamera (this node: turns left/right = yaw)
##     Pitch            (turns up/down)
##       SpringArm3D    (pulls the camera in when a wall is behind you)
##         Camera3D
##
## It knows nothing about the player. Put it inside anything that should be
## followed. The owner must not rotate itself, only its visuals, otherwise the
## camera would spin along with it.

@export var pitch_pivot: Node3D
@export var spring_arm: SpringArm3D
@export var camera: Camera3D
@export var mouse_sensitivity: float = 0.0025
@export_range(-89.0, 0.0) var min_pitch_degrees: float = -60.0
@export_range(0.0, 89.0) var max_pitch_degrees: float = 45.0
## Layers the crosshair ray can hit: world (1) and enemy (3) by default.
@export_flags_3d_physics var aim_collision_mask: int = 1 | 4
@export var aim_distance: float = 100.0
## Capture the mouse on start. Esc frees it, a click captures it again.
@export var capture_mouse: bool = true


func _ready() -> void:
	if capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and capture_mouse:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look(event.relative * mouse_sensitivity)


## Turn by `amount` radians: x = left/right, y = up/down. Public so a gamepad
## stick or a test can turn the camera too.
func look(amount: Vector2) -> void:
	rotation.y -= amount.x
	pitch_pivot.rotation.x = clampf(
		pitch_pivot.rotation.x - amount.y,
		deg_to_rad(min_pitch_degrees),
		deg_to_rad(max_pitch_degrees)
	)


## The direction the camera looks, flattened onto the ground.
func get_flat_forward() -> Vector3:
	var forward := -global_basis.z
	forward.y = 0.0
	return forward.normalized()


## The point in the world under the crosshair (the centre of the screen).
## Bullets fly from the gun toward this point, so they land where you aim
## even though the gun is not where the camera is.
func get_aim_point() -> Vector3:
	var forward := -camera.global_basis.z
	# Start in front of the player, so things behind them are never "aimed at".
	var from := camera.global_position + forward * spring_arm.get_hit_length()
	var to := from + forward * aim_distance
	if not is_inside_tree():
		return to
	var query := PhysicsRayQueryParameters3D.create(from, to, aim_collision_mask)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.position if hit else to
