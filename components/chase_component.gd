class_name ChaseComponent
extends Node
## A tiny AI "brain": steers a VelocityComponent toward the first node in a group.
##
## Want a different enemy behaviour (wander, keep distance, circle around)?
## Write another brain component with the same idea and swap it in the scene.

@export var velocity_component: VelocityComponent
@export var body: Node2D
@export var target_group: StringName = &"player"

var _target: Node2D


func _physics_process(delta: float) -> void:
	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(target_group) as Node2D
	if _target == null:
		velocity_component.decelerate(delta)
		return
	var direction := body.global_position.direction_to(_target.global_position)
	velocity_component.accelerate_in_direction(direction, delta)
