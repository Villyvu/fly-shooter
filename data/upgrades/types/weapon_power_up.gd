class_name WeaponPowerUp
extends Upgrade
## Temporary: swaps the ship's weapon for `duration` seconds.
##
## Same base class as the permanent stat ups, so the pickup, the collector and
## the dropper treat it exactly the same. Only apply() is different: instead
## of changing a number forever, it hands a Weapon to the ShooterComponent,
## and the shooter owns the countdown back to its default weapon.

@export var weapon: Weapon
@export var duration: float = 8.0


func apply(target: Node) -> void:
	var shooter := find_component(target, ShooterComponent) as ShooterComponent
	if shooter and weapon:
		shooter.equip_weapon(weapon, duration)


func is_temporary() -> bool:
	return true
