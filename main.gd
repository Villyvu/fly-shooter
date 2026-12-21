extends Node3D
## Top-level game flow: pause on death, restart on R or a click.
## Main runs while paused (process_mode = Always); everything under World pauses.


func _ready() -> void:
	EventBus.player_died.connect(_on_player_died)


func _on_player_died() -> void:
	get_tree().paused = true
	# Give the mouse back so the player can click to restart.
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _unhandled_input(event: InputEvent) -> void:
	if not get_tree().paused:
		return
	var clicked: bool = event is InputEventMouseButton and event.pressed
	if clicked or event.is_action_pressed(&"restart"):
		get_tree().paused = false
		get_tree().reload_current_scene()
