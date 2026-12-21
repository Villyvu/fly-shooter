class_name HealthComponent
extends Node
## Tracks hit points for whatever it is attached to.
##
## It knows nothing about players, enemies or UI. It only stores a number and
## announces changes through signals. Anything that has health (player, enemy,
## breakable crate...) can reuse it as-is.

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_health: int = 3

var current_health: int = -1


func _ready() -> void:
	# Only fill up if nobody called setup() before we entered the tree.
	if current_health < 0:
		setup(max_health)


## Sets a new maximum and refills health. Call this to configure from data.
func setup(new_max_health: int) -> void:
	max_health = maxi(1, new_max_health)
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int) -> void:
	if amount <= 0 or is_dead():
		return
	current_health = maxi(current_health - amount, 0)
	damaged.emit(amount)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		died.emit()


func heal(amount: int) -> void:
	if amount <= 0 or is_dead():
		return
	var before := current_health
	current_health = mini(current_health + amount, max_health)
	if current_health != before:
		healed.emit(current_health - before)
		health_changed.emit(current_health, max_health)


func is_dead() -> bool:
	return current_health == 0
