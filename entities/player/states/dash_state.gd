extends State
## Dashing: a short burst of speed with invulnerability (Shift).
## enter()/exit() make sure the invulnerability is always switched off again.

var player: Player
var _time_left := 0.0


func _ready() -> void:
	player = owner as Player


func enter() -> void:
	# Only the ground part: a dash in the air keeps falling normally.
	var dash := player.get_dash_direction() * player.dash_speed
	player.velocity_component.velocity.x = dash.x
	player.velocity_component.velocity.z = dash.z
	player.hurtbox.invulnerable = true
	player.body_mesh.transparency = 0.6
	_time_left = player.dash_duration
	player.start_dash_cooldown()


func exit() -> void:
	player.hurtbox.invulnerable = false
	player.body_mesh.transparency = 0.0


func physics_update(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		request(&"move" if player.get_input_direction() != Vector3.ZERO else &"idle")
