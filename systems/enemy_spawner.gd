class_name EnemySpawner
extends Node2D
## Spawns random enemy types just above the top of the screen, faster and
## faster over time. Where they fly after that is up to their brain component.
## Add a new enemy type by adding an EnemyStats resource to enemy_types.

@export var enemy_scene: PackedScene
@export var enemy_types: Array[EnemyStats] = []
## Enemies appear at a random x between these, at spawn_y (above the screen).
@export var spawn_min_x: float = 40.0
@export var spawn_max_x: float = 500.0
@export var spawn_y: float = -40.0
@export var start_interval: float = 1.4
@export var min_interval: float = 0.3
## Each spawn multiplies the interval by this, so the game gets harder.
@export var interval_decay: float = 0.975

var _interval := 0.0
var _time_left := 1.0


func _ready() -> void:
	_interval = start_interval


func _physics_process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		spawn_enemy()
		_interval = maxf(min_interval, _interval * interval_decay)
		_time_left = _interval


func spawn_enemy() -> Enemy:
	if enemy_scene == null or enemy_types.is_empty():
		return null
	var enemy := enemy_scene.instantiate() as Enemy
	enemy.stats = enemy_types.pick_random()
	enemy.position = Vector2(randf_range(spawn_min_x, spawn_max_x), spawn_y)
	add_child(enemy)
	return enemy
