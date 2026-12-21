class_name Enemy
extends CharacterBody3D
## An enemy is mostly glue: it wires its components together and applies its
## EnemyStats. The actual behaviour lives in the components.
##
## Which way it walks is decided by a brain component in the scene
## (ChaseComponent in enemy.tscn, KeepDistanceComponent in ranged_enemy.tscn).
## Whether it shoots is decided by data: stats.weapon.

@export var stats: EnemyStats
@export var target_group: StringName = &"player"
@export var turn_speed: float = 8.0

var _target: Node3D

@onready var visual: Node3D = $Visual
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var muzzle: Marker3D = $Visual/Muzzle
@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var health_component: HealthComponent = $HealthComponent
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var contact_hitbox: HitboxComponent = $ContactHitbox
@onready var shooter: ShooterComponent = $ShooterComponent


func _ready() -> void:
	if stats:
		_apply_stats(stats)
	health_component.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	velocity_component.move(self, delta)
	if not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group(target_group) as Node3D
	if _target == null:
		return
	_face(_target.global_position, delta)
	if stats and stats.weapon:
		_try_attack()


func _apply_stats(data: EnemyStats) -> void:
	health_component.setup(data.max_health)
	velocity_component.max_speed = data.move_speed
	velocity_component.acceleration = data.acceleration
	contact_hitbox.damage = data.contact_damage
	var material := StandardMaterial3D.new()
	material.albedo_color = data.color
	material.roughness = 0.7
	body_mesh.material_override = material
	# Grow from the feet up: children of scaled nodes move with them, but the
	# body's own shape has to be lifted by hand so it doesn't sink into the floor.
	for node: Node3D in [visual, collision, hurtbox, contact_hitbox]:
		node.scale = Vector3.ONE * data.size_scale
	collision.position.y *= data.size_scale
	if data.weapon:
		shooter.default_weapon = data.weapon
		shooter.reset_weapon()


func _face(point: Vector3, delta: float) -> void:
	var to_point := point - global_position
	if Vector2(to_point.x, to_point.z).length() < 0.01:
		return
	# Godot's "forward" is -Z, so the angle is measured from there.
	var angle := atan2(-to_point.x, -to_point.z)
	visual.rotation.y = lerp_angle(visual.rotation.y, angle, minf(turn_speed * delta, 1.0))


## Same ShooterComponent as the player's gun. It just gets aimed by code.
func _try_attack() -> void:
	var aim := _target.global_position + Vector3.UP * 0.9
	if muzzle.global_position.distance_to(aim) <= stats.attack_range:
		shooter.try_shoot(muzzle.global_position, muzzle.global_position.direction_to(aim))


func _on_died() -> void:
	var points := stats.score_value if stats else 0
	EventBus.enemy_died.emit(points, global_position)
	queue_free()
