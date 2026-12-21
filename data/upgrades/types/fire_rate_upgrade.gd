class_name FireRateUpgrade
extends Upgrade
## Shoot faster.

@export var multiplier: float = 1.2
@export var max_shots_per_second: float = 20.0


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter:
		shooter.shots_per_second = minf(shooter.shots_per_second * multiplier, max_shots_per_second)
