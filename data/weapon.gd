class_name Weapon
extends Resource
## How a gun fires: rate, bullet pattern, bullet look. Pure data, like EnemyStats.
##
## The ship always has a weapon. It starts with the default one (Blaster) and
## power-ups swap in another for a few seconds. Permanent stat ups (damage,
## fire rate) are NOT stored here: they live on the ShooterComponent and are
## combined with whichever weapon is equipped, so they keep working with every gun.

@export var display_name: String = "Blaster"
@export var color: Color = Color(0.7, 0.95, 1)
@export var shots_per_second: float = 4.0
## Bullets fired at once. More than one fans out evenly around the aim direction.
@export var projectiles_per_shot: int = 1
## Angle between neighbouring bullets in a fan (they fan out sideways).
@export var fan_degrees: float = 9.0
## Random wobble added to every bullet, in every direction.
@export var spread_degrees: float = 1.5
## Multiplies the ship's damage stat. 3 = this gun hits three times as hard.
@export var damage_multiplier: float = 1.0
## Metres per second.
@export var projectile_speed: float = 45.0
## Bigger bullets are easier to land (their hitbox grows too).
@export var projectile_scale: float = 1.0


## Angle offsets (degrees) for each bullet in one shot, centred on 0.
## 1 bullet -> [0], 2 -> [-4.5, 4.5], 3 -> [-9, 0, 9] (with fan_degrees = 9).
func get_fan_angles() -> Array[float]:
	var angles: Array[float] = []
	var count := maxi(projectiles_per_shot, 1)
	for i in count:
		angles.append((i - (count - 1) / 2.0) * fan_degrees)
	return angles
