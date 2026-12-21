class_name ShooterComponent
extends Node
## Spawns projectiles with a fire-rate limit. Knows nothing about input:
## the player calls try_shoot() every frame (auto-fire), a turret could call it from a timer.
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


## Returns true if projectiles were fired.
func try_shoot(origin: Vector2, direction: Vector2) -> bool:
	if _cooldown > 0.0 or projectile_scene == null or direction == Vector2.ZERO:
		return false
	_cooldown = 1.0 / get_shots_per_second()
	for angle in weapon.get_fan_angles():
		var projectile := projectile_scene.instantiate()
		var wobble := randf_range(-weapon.spread_degrees, weapon.spread_degrees)
		projectile.direction = direction.rotated(deg_to_rad(angle + wobble))
		projectile.damage = get_damage()
		projectile.speed = weapon.projectile_speed
		projectile.color = weapon.color
		projectile.scale = Vector2.ONE * weapon.projectile_scale
		# Projectiles live in the level, not inside the shooter, so they keep
		# flying if the shooter moves or dies.
		get_tree().current_scene.add_child(projectile)
		projectile.global_position = origin
	return true
