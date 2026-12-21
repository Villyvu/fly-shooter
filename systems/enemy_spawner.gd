class_name EnemySpawner
extends Node3D
## Spawns random enemy types at random spots in the arena, away from the
## player, faster and faster over time. Where they walk after that is up to
## their brain component. Add a new enemy type by adding an EnemyStats resource
## to enemy_types.
##
## If a DifficultyDirector is wired in, it only picks types whose min_level has
## been reached, and spawns them with scaled-up stats. Without one, it still
## works and spawns everything at base strength.

@export var enemy_scene: PackedScene
@export var difficulty: DifficultyDirector
@export var enemy_types: Array[EnemyStats] = []
## Enemies appear inside a square of this half-size around the spawner (m).
@export var arena_half_size: float = 17.0
## Never spawn closer than this to the player, so nothing pops up in your face.
@export var min_distance_from_player: float = 10.0
@export var start_interval: float = 1.8
@export var min_interval: float = 0.45
## Each spawn multiplies the interval by this, so the game gets harder.
@export var interval_decay: float = 0.975

var _interval := 0.0
var _time_left := 1.5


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
	var level := difficulty.level if difficulty else 0
	var available := enemy_types.filter(func(s: EnemyStats) -> bool: return s.min_level <= level)
	if available.is_empty():
		available = enemy_types
	var base_stats: EnemyStats = available.pick_random()
	# A type can bring its own scene (e.g. a different AI brain).
	var scene := base_stats.scene if base_stats.scene else enemy_scene
	var enemy := scene.instantiate() as Enemy
	enemy.stats = difficulty.scale_stats(base_stats) if difficulty else base_stats
	add_child(enemy)
	enemy.global_position = pick_spawn_point()
	return enemy


## A random point on the floor that is far enough from the player. Gives up
## after a few tries and uses the last one, so it can never loop forever.
func pick_spawn_point() -> Vector3:
	var player := get_tree().get_first_node_in_group(&"player") as Node3D
	var point := global_position
	for attempt in 12:
		point = global_position + Vector3(
			randf_range(-arena_half_size, arena_half_size), 0.0,
			randf_range(-arena_half_size, arena_half_size))
		if player == null or point.distance_to(player.global_position) >= min_distance_from_player:
			break
	return point
