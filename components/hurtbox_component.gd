class_name HurtboxComponent
extends Area3D
## The part of something that RECEIVES damage. Forwards hits to a HealthComponent.
##
## Set collision_mask to the layer of the attacks that should hurt this thing
## (player hurtbox -> "enemy_attacks", enemy hurtbox -> "player_attacks").

signal hit_received(hitbox: HitboxComponent)

@export var health_component: HealthComponent
## Seconds of invulnerability after each hit. 0 means "can be hit every frame".
@export var invulnerability_time: float = 0.0

## Set from outside for temporary immunity (e.g. while dashing).
var invulnerable := false

var _iframes_left := 0.0


func _ready() -> void:
	# Nothing needs to detect a hurtbox; it does the detecting.
	monitorable = false


func _physics_process(delta: float) -> void:
	if _iframes_left > 0.0:
		_iframes_left -= delta
		return
	if invulnerable or not monitoring:
		return
	for area in get_overlapping_areas():
		var hitbox := area as HitboxComponent
		if hitbox and hitbox.can_hit():
			_receive_hit(hitbox)
			if invulnerability_time > 0.0:
				_iframes_left = invulnerability_time
				return


func _receive_hit(hitbox: HitboxComponent) -> void:
	if health_component:
		health_component.take_damage(hitbox.damage)
	hitbox.register_hit(self)
	hit_received.emit(hitbox)
