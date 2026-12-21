class_name DespawnOffscreenComponent
extends Node
## Frees its target once it has left the visible screen by more than `margin`.
##
## Enemies, pickups and bullets all leave the screen in a vertical shooter.
## Instead of each script checking its own position, they all reuse this.
## (Godot's built-in VisibleOnScreenNotifier2D does a similar job; this version
## also works in headless tests, where nothing is ever "visible".)

@export var target: Node2D
## How far outside the screen (px) the target may go before it is removed.
## Keep it larger than the distance above the screen where enemies spawn.
@export var margin: float = 120.0


func _physics_process(_delta: float) -> void:
	if target == null:
		return
	var allowed := target.get_viewport_rect().grow(margin)
	if not allowed.has_point(target.global_position):
		target.queue_free()
