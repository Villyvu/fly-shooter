class_name Enemy
extends CharacterBody2D
## An enemy is mostly glue: it wires its components together and applies its
## EnemyStats. The actual behaviour lives in the components.

@export var stats: EnemyStats

@onready var visual: Node2D = $Visual
@onready var body_polygon: Polygon2D = $Visual/Body
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var contact_hitbox: HitboxComponent = $ContactHitbox


func _ready() -> void:
	if stats:
		_apply_stats(stats)
	health_component.died.connect(_on_died)


func _physics_process(_delta: float) -> void:
	velocity_component.move(self)


func _apply_stats(data: EnemyStats) -> void:
	health_component.setup(data.max_health)
	velocity_component.max_speed = data.move_speed
	velocity_component.acceleration = data.acceleration
	contact_hitbox.damage = data.contact_damage
	body_polygon.color = data.color
	for node: Node2D in [visual, collision, hurtbox, contact_hitbox]:
		node.scale = Vector2.ONE * data.size_scale


func _on_died() -> void:
	var points := stats.score_value if stats else 0
	EventBus.enemy_died.emit(points, global_position)
	queue_free()
