extends Node2D
## Top-level game flow: pause on death, restart on R or a tap.
## Main runs while paused (process_mode = Always); everything under World pauses.


func _ready() -> void:
	EventBus.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if not get_tree().paused:
		return
	var tapped: bool = event is InputEventScreenTouch and event.pressed
	if tapped or event.is_action_pressed(&"restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
