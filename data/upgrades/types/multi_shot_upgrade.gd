class_name MultiShotUpgrade
extends Upgrade
## One more bullet per shot, fanned out.

@export var extra_projectiles: int = 1
@export var max_projectiles: int = 7


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter:
		shooter.projectiles_per_shot = mini(shooter.projectiles_per_shot + extra_projectiles, max_projectiles)
