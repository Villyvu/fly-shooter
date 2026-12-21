class_name Projectile
extends Node2D
## Flies straight, deals damage through its HitboxComponent, then disappears.

@export var speed: float = 900.0
@export var lifetime: float = 1.2

var direction := Vector2.UP
## Set by whoever fires it (ShooterComponent) before it enters the tree.
var damage := 1

@onready var hitbox: HitboxComponent = $HitboxComponent


func _ready() -> void:
	rotation = direction.angle()
	hitbox.damage = damage
	hitbox.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_hit_landed(_hurtbox: Area2D) -> void:
	queue_free()
