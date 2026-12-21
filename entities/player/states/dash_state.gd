extends State
## Dashing: a short burst of speed with invulnerability.
## enter()/exit() make sure the invulnerability is always switched off again.

var player: Player
var _time_left := 0.0


func _ready() -> void:
	player = owner as Player


func enter() -> void:
	var direction := player.get_input_direction()
	if direction == Vector2.ZERO:
		direction = player.get_aim_direction()
	player.velocity_component.velocity = direction.normalized() * player.dash_speed
	player.hurtbox.invulnerable = true
	player.visual.modulate.a = 0.45
	_time_left = player.dash_duration
	player.start_dash_cooldown()


func exit() -> void:
	player.hurtbox.invulnerable = false
	player.visual.modulate.a = 1.0


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		request(&"move" if player.get_input_direction() != Vector2.ZERO else &"idle")
