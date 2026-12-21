class_name Projectile
extends Node3D
## Flies straight, deals damage through its HitboxComponent, then disappears.
## A LifetimeComponent removes it if it never hits anything.
##
## Which side it is on (player's or enemy's bullet) is only the collision layer
## of its hitbox, so the same script is used by projectile.tscn and
## enemy_projectile.tscn.

@export var speed: float = 45.0
## Bullets stop at walls: layers that block them (world = 1).
@export_flags_3d_physics var blocked_by: int = 1

## Set by whoever fires it (ShooterComponent) before it enters the tree.
var direction := Vector3.FORWARD
var damage := 1
var color := Color(0.7, 0.95, 1)

@onready var hitbox: HitboxComponent = $HitboxComponent
@onready var visual: MeshInstance3D = $Visual


func _ready() -> void:
	direction = direction.normalized()
	# Point -Z (Godot's "forward") along the flight direction, keeping the size.
	var size := scale
	var up := Vector3.UP if absf(direction.y) < 0.99 else Vector3.BACK
	basis = Basis.looking_at(direction, up).scaled(size)
	hitbox.damage = damage
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	visual.material_override = material
	hitbox.hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	var motion := direction * speed * delta
	if _hits_wall(motion):
		queue_free()
		return
	global_position += motion


## Fast bullets could skip through a thin wall in one frame, so cast a ray
## along this frame's movement instead of waiting for an overlap.
func _hits_wall(motion: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + motion, blocked_by)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _on_hit_landed(_hurtbox: Area3D) -> void:
	queue_free()
