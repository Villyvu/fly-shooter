class_name DifficultyDirector
extends Node
## Owns "how hard is the game right now?". Nothing else keeps track of time.
##
## Every `seconds_per_level` the level goes up by one. The spawner asks for
## scaled enemy stats, so enemies get tougher without enemy.gd knowing why.
## Other systems (music, background colour...) can listen to
## EventBus.difficulty_changed instead of asking the spawner.

@export var seconds_per_level: float = 20.0
## Extra enemy health per level: 0.3 = +30% of the base value each level.
@export var health_growth_per_level: float = 0.3
@export var speed_growth_per_level: float = 0.04
@export var max_speed_multiplier: float = 1.6

## Seconds since the run started. Public so tests (and cheats) can skip ahead.
var elapsed := 0.0
var level := 0


func _ready() -> void:
	EventBus.difficulty_changed.emit.call_deferred(level)


func _physics_process(delta: float) -> void:
	elapsed += delta
	var new_level := floori(elapsed / seconds_per_level)
	if new_level != level:
		level = new_level
		EventBus.difficulty_changed.emit(level)


func get_health_multiplier() -> float:
	return 1.0 + health_growth_per_level * level


func get_speed_multiplier() -> float:
	return minf(1.0 + speed_growth_per_level * level, max_speed_multiplier)


## A copy of `stats` adjusted for the current level.
func scale_stats(stats: EnemyStats) -> EnemyStats:
	return stats.scaled(get_health_multiplier(), get_speed_multiplier())
