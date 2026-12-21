class_name MoveSpeedUpgrade
extends Upgrade
## Permanent: the ship flies faster. Works on anything with a VelocityComponent.

## Metres per second added each time.
@export var extra_speed: float = 0.8
@export var max_speed: float = 12.0


func apply(target: Node) -> void:
	var movement := find_component(target, VelocityComponent) as VelocityComponent
	if movement:
		var before := movement.max_speed
		movement.max_speed = minf(movement.max_speed + extra_speed, max_speed)
		# Keep how "snappy" it feels the same: scale acceleration along with speed.
		movement.acceleration *= movement.max_speed / before
