class_name ChaseComponent
extends Node
## A tiny AI "brain": steers a VelocityComponent toward the first node in a group.
##
## Want a different enemy behaviour (wander, keep distance, circle around)?
## Write another brain component with the same inputs and swap it in the scene.
## KeepDistanceComponent is exactly that.

@export var velocity_component: VelocityComponent
@export var body: Node3D
## What to chase. Leave empty to use the first node in target_group.
@export var target: Node3D
@export var target_group: StringName = &"player"


func _physics_process(delta: float) -> void:
	velocity_component.accelerate_in_direction(get_direction(), delta)


## Where this brain wants to go right now (flat, length 0..1). Split out so it
## can be tested without physics.
func get_direction() -> Vector3:
	if not is_instance_valid(target) and is_inside_tree():
		target = get_tree().get_first_node_in_group(target_group) as Node3D
	if not is_instance_valid(target):
		return Vector3.ZERO
	return direction_between(body.global_position, target.global_position)


## The decision itself, as pure maths: no nodes, so tests can call it directly.
static func direction_between(from: Vector3, to: Vector3) -> Vector3:
	var flat := to - from
	flat.y = 0.0
	return flat.normalized()
