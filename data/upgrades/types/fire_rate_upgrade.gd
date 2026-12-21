class_name FireRateUpgrade
extends Upgrade
## Permanent: shoot faster, whatever weapon is equipped.

@export var multiplier: float = 1.15
@export var max_multiplier: float = 3.0


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter:
		shooter.fire_rate_multiplier = minf(shooter.fire_rate_multiplier * multiplier, max_multiplier)
