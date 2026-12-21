class_name ShooterComponent
extends Node
## Spawns projectiles with a fire-rate limit. Knows nothing about input:
## the player calls try_shoot() every frame (auto-fire), a turret could call it from a timer.
##
## The numbers below are plain variables on purpose, so upgrades can change
## them at runtime (see data/upgrades/).

@export var projectile_scene: PackedScene
@export var shots_per_second: float = 4.0
## Bullets fired at once. More than one fans out evenly around the aim direction.
@export var projectiles_per_shot: int = 1
## Angle between neighbouring bullets in a fan.
@export var fan_degrees: float = 9.0
## Random wobble added to every bullet.
@export var spread_degrees: float = 1.5
@export var damage: int = 1

var _cooldown := 0.0


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Returns true if projectiles were fired.
func try_shoot(origin: Vector2, direction: Vector2) -> bool:
	if _cooldown > 0.0 or projectile_scene == null or direction == Vector2.ZERO:
		return false
	_cooldown = 1.0 / shots_per_second
	for angle in get_fan_angles():
		var projectile := projectile_scene.instantiate()
		var wobble := randf_range(-spread_degrees, spread_degrees)
		projectile.direction = direction.rotated(deg_to_rad(angle + wobble))
		projectile.damage = damage
		# Projectiles live in the level, not inside the shooter, so they keep
		# flying if the shooter moves or dies.
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = origin
	return true


## Angle offsets (degrees) for each bullet in one shot, centred on 0.
## 1 bullet -> [0], 2 -> [-4.5, 4.5], 3 -> [-9, 0, 9] (with fan_degrees = 9).
func get_fan_angles() -> Array[float]:
	var angles: Array[float] = []
	var count := maxi(projectiles_per_shot, 1)
	for i in count:
		angles.append((i - (count - 1) / 2.0) * fan_degrees)
	return angles
