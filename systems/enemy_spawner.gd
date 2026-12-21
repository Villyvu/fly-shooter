class_name EnemySpawner
extends Node2D
## Spawns random enemy types inside the arena, faster and faster over time.
## Add a new enemy type by adding an EnemyStats resource to enemy_types.

@export var enemy_scene: PackedScene
@export var enemy_types: Array[EnemyStats] = []
@export var arena := Rect2(60, 60, 1160, 600)
@export var start_interval: float = 1.6
@export var min_interval: float = 0.35
## Each spawn multiplies the interval by this, so the game gets harder.
@export var interval_decay: float = 0.97
@export var min_distance_from_player: float = 240.0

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
	enemy.position = _pick_spawn_point()
	add_child(enemy)
	return enemy


func _pick_spawn_point() -> Vector2:
	var player := get_tree().get_first_node_in_group(&"player") as Node2D
	var point := Vector2.ZERO
	for attempt in 12:
		point = Vector2(
			randf_range(arena.position.x, arena.end.x),
			randf_range(arena.position.y, arena.end.y)
		)
		if player == null or point.distance_to(player.global_position) >= min_distance_from_player:
			break
	return point
