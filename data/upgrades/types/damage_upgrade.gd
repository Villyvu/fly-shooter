class_name DamageUpgrade
extends Upgrade
## Permanent: every bullet hits harder, whatever weapon is equipped.

@export var extra_damage: int = 1
@export var max_damage: int = 8


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter:
		shooter.base_damage = mini(shooter.base_damage + extra_damage, max_damage)
