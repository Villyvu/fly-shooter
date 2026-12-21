class_name Player
extends CharacterBody2D
## The player wires components together and owns the order of updates.
## Movement rules per situation live in the state scripts under states/.

@export var dash_speed: float = 750.0
@export var dash_duration: float = 0.16
@export var dash_cooldown: float = 0.6

var _dash_cooldown_left := 0.0

@onready var visual: Node2D = $Visual
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var shooter: ShooterComponent = $ShooterComponent
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	add_to_group(&"player")
	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_died)
	# Deferred so listeners further down the tree (the HUD) are ready first.
	_on_health_changed.call_deferred(health_component.current_health, health_component.max_health)


func _physics_process(delta: float) -> void:
	_dash_cooldown_left = maxf(_dash_cooldown_left - delta, 0.0)
	var aim := get_aim_direction()
	visual.rotation = aim.angle()
	if Input.is_action_pressed(&"shoot"):
		shooter.try_shoot(global_position, aim)
	# 1) let the current state decide the velocity, 2) then move. Explicit order.
	state_machine.physics_update(delta)
	velocity_component.move(self)


func get_input_direction() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")


func get_aim_direction() -> Vector2:
	var to_mouse := get_global_mouse_position() - global_position
	return to_mouse.normalized() if to_mouse.length() > 1.0 else Vector2.RIGHT


func can_dash() -> bool:
	return _dash_cooldown_left <= 0.0


func start_dash_cooldown() -> void:
	_dash_cooldown_left = dash_cooldown


func _on_health_changed(current: int, maximum: int) -> void:
	# Translate a local signal into a global event for distant listeners.
	EventBus.player_health_changed.emit(current, maximum)


func _on_died() -> void:
	set_physics_process(false)
	hurtbox.set_deferred(&"monitoring", false)
	visual.hide()
	EventBus.player_died.emit()
