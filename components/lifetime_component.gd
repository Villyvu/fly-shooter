class_name LifetimeComponent
extends Node
## Frees its target after `lifetime` seconds. Bullets and pickups both reuse it.
##
## In the old vertical shooter, things were removed when they flew off screen.
## In an arena nothing leaves the screen, so "how long may this exist?" became
## its own tiny component.

## Emitted once, `warning_time` seconds before the target disappears.
signal expiring

@export var target: Node
@export var lifetime: float = 10.0
@export var warning_time: float = 0.0

var time_left := 0.0
var _warned := false


func _ready() -> void:
	time_left = lifetime


func _physics_process(delta: float) -> void:
	time_left -= delta
	if not _warned and time_left <= warning_time:
		_warned = true
		expiring.emit()
	if time_left <= 0.0 and target:
		target.queue_free()
