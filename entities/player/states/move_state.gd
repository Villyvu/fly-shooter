extends State
## Walking: accelerate toward the input direction.

var player: Player


func _ready() -> void:
	player = owner as Player


func physics_update(delta: float) -> void:
	if Input.is_action_just_pressed(&"dash") and player.can_dash():
		request(&"dash")
		return
	var direction := player.get_input_direction()
	if direction == Vector2.ZERO:
		request(&"idle")
		return
	player.velocity_component.accelerate_in_direction(direction, delta)
