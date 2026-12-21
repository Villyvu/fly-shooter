class_name HitboxComponent
extends Area2D
## The part of something that DEALS damage (a bullet, a sword, an enemy's body).
##
## It does not search for targets. Hurtboxes find hitboxes that overlap them,
## so the damage rule lives in one place (HurtboxComponent). Who can hit whom
## is decided by collision layers in the scene, not by code.

## Emitted after a hurtbox accepted a hit from this hitbox.
signal hit_landed(hurtbox: Area2D)

@export var damage: int = 1
## If true, this hitbox can only hit once (e.g. a bullet).
@export var single_hit: bool = false

var _spent := false


func _ready() -> void:
	# Hitboxes are found by hurtboxes; they never need to look themselves.
	monitoring = false


func can_hit() -> bool:
	return not _spent


func register_hit(hurtbox: Area2D) -> void:
	if single_hit:
		_spent = true
	hit_landed.emit(hurtbox)
