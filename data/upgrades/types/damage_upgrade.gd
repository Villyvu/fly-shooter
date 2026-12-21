class_name DamageUpgrade
extends Upgrade
## Every bullet hits harder.

@export var extra_damage: int = 1
@export var max_damage: int = 5


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter:
		shooter.damage = mini(shooter.damage + extra_damage, max_damage)
