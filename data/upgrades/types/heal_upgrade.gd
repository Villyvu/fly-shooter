class_name HealUpgrade
extends Upgrade
## Repairs the ship. Reuses HealthComponent.heal(), which already caps at max.

@export var amount: int = 1


func apply(target: Node) -> void:
	var health := find_component(target, HealthComponent) as HealthComponent
	if health:
		health.heal(amount)
