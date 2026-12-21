class_name ShooterComponent
extends Node
## Spawns projectiles with a fire-rate limit. Knows nothing about input or aiming:
## the player calls try_shoot() while the mouse button is held, and an enemy
## calls it when the player is in range. Same component, two very different owners.
##
## Two kinds of numbers meet here:
## * `weapon` (a Weapon resource) says HOW the gun fires. Power-ups swap it
##   for a few seconds with equip_weapon(), then it falls back to default_weapon.
## * `base_damage` and `fire_rate_multiplier` are the ship's permanent stats.
##   Stat ups raise them, and they apply on top of whatever weapon is equipped.

## Emitted when the weapon changes. duration is 0 for the default weapon.
signal weapon_changed(weapon: Weapon, duration: float)

@export var projectile_scene: PackedScene
@export var default_weapon: Weapon
## Permanent damage stat; the weapon's damage_multiplier scales it.
@export var base_damage: int = 1
## Permanent fire-rate stat; multiplies the weapon's shots_per_second.
@export var fire_rate_multiplier: float = 1.0

var weapon: Weapon
## Seconds until a temporary weapon runs out. 0 = using the default weapon.
var weapon_time_left := 0.0

var _cooldown := 0.0


func _ready() -> void:
	if weapon == null:
		weapon = default_weapon if default_weapon else Weapon.new()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	if weapon_time_left > 0.0:
		weapon_time_left -= delta
		if weapon_time_left <= 0.0:
			reset_weapon()


## Use `new_weapon` for `duration` seconds. Picking up the same weapon again
## restarts its timer; a different one replaces it.
func equip_weapon(new_weapon: Weapon, duration: float) -> void:
	weapon = new_weapon
	weapon_time_left = duration
	weapon_changed.emit(weapon, duration)


func reset_weapon() -> void:
	weapon = default_weapon if default_weapon else Weapon.new()
	weapon_time_left = 0.0
	weapon_changed.emit(weapon, 0.0)


func get_shots_per_second() -> float:
	return weapon.shots_per_second * fire_rate_multiplier


func get_damage() -> int:
	return maxi(1, roundi(base_damage * weapon.damage_multiplier))


## Returns true if projectiles were fired. `direction` is where to shoot in
## world space; the weapon's fan spreads sideways around it.
func try_shoot(origin: Vector3, direction: Vector3) -> bool:
	if _cooldown > 0.0 or projectile_scene == null or direction.is_zero_approx():
		return false
	_cooldown = 1.0 / get_shots_per_second()
	direction = direction.normalized()
	for angle in weapon.get_fan_angles():
		var projectile := projectile_scene.instantiate()
		projectile.direction = spread_direction(direction, angle, weapon.spread_degrees)
		projectile.damage = get_damage()
		projectile.speed = weapon.projectile_speed
		projectile.color = weapon.color
		projectile.scale = Vector3.ONE * weapon.projectile_scale
		# Projectiles live in the level, not inside the shooter, so they keep
		# flying if the shooter moves or dies.
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = origin
	return true


## Turns `direction` sideways by `fan_degrees` (around the up axis, so a fan is
## flat like a shotgun blast) and adds up to `wobble_degrees` of random spread
## in every direction. Static and pure, so it is easy to test.
static func spread_direction(direction: Vector3, fan_degrees: float, wobble_degrees: float) -> Vector3:
	var yaw := deg_to_rad(fan_degrees + randf_range(-wobble_degrees, wobble_degrees))
	var result := direction.rotated(Vector3.UP, yaw)
	var side := result.cross(Vector3.UP)
	if side.is_zero_approx():
		return result
	var pitch := deg_to_rad(randf_range(-wobble_degrees, wobble_degrees))
	return result.rotated(side.normalized(), pitch)
