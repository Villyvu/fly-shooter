class_name EnemyStats
extends Resource
## Data for one enemy type. Make a new enemy by creating a new .tres file in the
## editor (right-click > New Resource > EnemyStats), no new code needed.
##
## This is "data-driven design": code says HOW enemies work, resources say
## WHAT each enemy is.

@export var display_name: String = "Enemy"
@export var max_health: int = 2
## Metres per second. The player runs at about 7.
@export var move_speed: float = 3.5
@export var acceleration: float = 15.0
@export var contact_damage: int = 1
@export var score_value: int = 10
@export var color: Color = Color(1, 0.35, 0.35)
@export_range(0.5, 3.0, 0.05) var size_scale: float = 1.0
## This enemy only starts appearing once the difficulty reaches this level.
@export var min_level: int = 0

@export_group("Optional")
## A ranged enemy: give it a Weapon and it shoots at the player when in range.
## Leave empty for enemies that only hurt by touching you.
@export var weapon: Weapon
@export var attack_range: float = 16.0
## Use a different enemy scene for this type (e.g. one with another AI brain).
## Empty = the spawner's default enemy scene.
@export var scene: PackedScene


## A tougher copy of these stats. The original .tres file is never changed,
## so every spawn starts from the same tuned numbers.
func scaled(health_multiplier: float, speed_multiplier: float) -> EnemyStats:
	var copy := duplicate() as EnemyStats
	copy.max_health = maxi(1, roundi(max_health * health_multiplier))
	copy.move_speed = move_speed * speed_multiplier
	copy.acceleration = acceleration * speed_multiplier
	# Tougher enemies are worth more.
	copy.score_value = roundi(score_value * health_multiplier)
	return copy
