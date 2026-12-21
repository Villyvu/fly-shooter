class_name UpgradeDropper
extends Node3D
## Sometimes drops a random upgrade where an enemy died.
##
## Another listener on EventBus.enemy_died, next to ScoreKeeper. Enemies have
## no idea that drops exist. Add a new upgrade by adding its .tres to `upgrades`.

@export var pickup_scene: PackedScene
@export var upgrades: Array[Upgrade] = []
@export_range(0.0, 1.0, 0.01) var drop_chance: float = 0.18

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	EventBus.enemy_died.connect(_on_enemy_died)


func _on_enemy_died(_score_value: int, at_position: Vector3) -> void:
	if _rng.randf() < drop_chance:
		# Deferred: enemies die during physics, and adding Area3Ds in the middle
		# of a physics step is not allowed.
		spawn_pickup.call_deferred(at_position)


func spawn_pickup(at_position: Vector3, upgrade: Upgrade = null) -> Pickup:
	if pickup_scene == null:
		return null
	if upgrade == null:
		upgrade = pick_upgrade()
	if upgrade == null:
		return null
	var pickup := pickup_scene.instantiate() as Pickup
	pickup.upgrade = upgrade
	pickup.position = to_local(at_position)
	add_child(pickup)
	return pickup


## Weighted random pick: drop_weight 3 is three times as likely as drop_weight 1.
func pick_upgrade() -> Upgrade:
	if upgrades.is_empty():
		return null
	var weights := PackedFloat32Array()
	for upgrade in upgrades:
		weights.append(maxf(upgrade.drop_weight, 0.0))
	var index := _rng.rand_weighted(weights)
	return upgrades[index] if index >= 0 else upgrades.pick_random()
