extends State
## Standing still: slow down, and leave as soon as there is input.

var player: Player


func _ready() -> void:
	player = owner as Player


func physics_update(delta: float) -> void:
	if Input.is_action_just_pressed(&"dash") and player.can_dash():
		request(&"dash")
		return
	if player.get_input_direction() != Vector3.ZERO:
		request(&"move")
		return
	player.velocity_component.decelerate(delta)
