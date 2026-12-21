class_name ShooterComponent
extends Node
## Spawns projectiles with a fire-rate limit. Knows nothing about input:
## the player calls try_shoot() from mouse input, a turret could call it from a timer.

@export var projectile_scene: PackedScene
@export var shots_per_second: float = 6.0
@export var spread_degrees: float = 4.0

var _cooldown := 0.0


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)


## Returns true if a projectile was fired.
func try_shoot(origin: Vector2, direction: Vector2) -> bool:
	if _cooldown > 0.0 or projectile_scene == null or direction == Vector2.ZERO:
		return false
	_cooldown = 1.0 / shots_per_second
	var projectile := projectile_scene.instantiate()
	projectile.direction = direction.rotated(deg_to_rad(randf_range(-spread_degrees, spread_degrees)))
	# Projectiles live in the level, not inside the shooter, so they keep
	# flying if the shooter turns or dies.
	get_tree().current_scene.add_child(projectile)
	projectile.global_position = origin
	return true
