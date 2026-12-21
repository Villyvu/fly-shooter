class_name DiveComponent
extends Node
## An AI "brain" for a vertical shooter: always flies down the screen, and
## steers sideways toward the first node in a group (the player's ship).
##
## Compare with ChaseComponent: same inputs (a VelocityComponent and a body),
## different decision. Swapping one for the other in enemy.tscn changes how
## enemies behave without touching enemy.gd.

@export var velocity_component: VelocityComponent
@export var body: Node2D
## What to steer toward. Leave empty to use the first node in target_group.
@export var target: Node2D
@export var target_group: StringName = &"player"
## 0 = fall straight down, 1 = steer hard toward the target.
@export_range(0.0, 1.0, 0.05) var homing: float = 0.5
## Horizontal distance (px) at which steering is at full strength.
@export var homing_range: float = 160.0



func _physics_process(delta: float) -> void:
	velocity_component.accelerate_in_direction(get_direction(), delta)


## Where this brain wants to go right now. Split out so it can be tested.
func get_direction() -> Vector2:
	if not is_instance_valid(target) and is_inside_tree():
		target = get_tree().get_first_node_in_group(target_group) as Node2D
	var sideways := 0.0
	if is_instance_valid(target):
		var dx := target.global_position.x - body.global_position.x
		sideways = clampf(dx / homing_range, -1.0, 1.0) * homing
	return Vector2(sideways, 1.0).normalized()
