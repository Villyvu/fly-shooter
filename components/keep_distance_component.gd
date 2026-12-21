class_name KeepDistanceComponent
extends Node
## An AI "brain" for ranged enemies: walk closer when far away, back off when
## too close, and circle around the target in between.
##
## Same inputs as ChaseComponent (a VelocityComponent, a body, a target), a
## different decision. Swapping one for the other changes how an enemy moves
## without touching enemy.gd.

@export var velocity_component: VelocityComponent
@export var body: Node3D
@export var target: Node3D
@export var target_group: StringName = &"player"
## The distance (m) this brain tries to stay at.
@export var preferred_distance: float = 9.0
## Inside preferred_distance ± tolerance it strafes instead of walking in or out.
@export var tolerance: float = 2.0
## 1 = circle clockwise, -1 = counter-clockwise.
@export var strafe_sign: float = 1.0


func _physics_process(delta: float) -> void:
	velocity_component.accelerate_in_direction(get_direction(), delta)


func get_direction() -> Vector3:
	if not is_instance_valid(target) and is_inside_tree():
		target = get_tree().get_first_node_in_group(target_group) as Node3D
	if not is_instance_valid(target):
		return Vector3.ZERO
	return decide(body.global_position, target.global_position)


## The decision itself, as pure maths: no nodes, so tests can call it directly.
func decide(from: Vector3, to: Vector3) -> Vector3:
	var to_target := to - from
	to_target.y = 0.0
	var distance := to_target.length()
	if distance < 0.001:
		return Vector3.ZERO
	var toward := to_target / distance
	if distance > preferred_distance + tolerance:
		return toward
	if distance < preferred_distance - tolerance:
		return -toward
	# Sideways = toward rotated 90° around the up axis.
	return toward.cross(Vector3.UP) * strafe_sign
