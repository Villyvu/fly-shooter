extends Node2D
## Top-level game flow: pause on death, restart on R.
## Main runs while paused (process_mode = Always); everything under World pauses.


func _ready() -> void:
	EventBus.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused and event.is_action_pressed(&"restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
