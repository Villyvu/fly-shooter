class_name EnemyStats
extends Resource
## Data for one enemy type. Make a new enemy by creating a new .tres file in the
## editor (right-click > New Resource > EnemyStats), no new code needed.
##
## This is "data-driven design": code says HOW enemies work, resources say
## WHAT each enemy is.

@export var display_name: String = "Enemy"
@export var max_health: int = 2
@export var move_speed: float = 120.0
@export var acceleration: float = 600.0
@export var contact_damage: int = 1
@export var score_value: int = 10
@export var color: Color = Color(1, 0.35, 0.35)
@export_range(0.5, 3.0, 0.05) var size_scale: float = 1.0
