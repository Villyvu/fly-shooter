class_name ScoreKeeper
extends Node
## Owns the score. Enemies don't add score themselves; they just announce that
## they died. That way enemies don't depend on a score system existing at all.

var score := 0


func _ready() -> void:
	EventBus.enemy_died.connect(_on_enemy_died)


func _on_enemy_died(score_value: int, _at_position: Vector3) -> void:
	score += score_value
	EventBus.score_changed.emit(score)
