class_name Player
extends CharacterBody2D
## The player's ship. It wires components together and owns the order of updates.
## Movement rules per situation live in the state scripts under states/.
##
## Vertical-shooter rules: the ship flies freely anywhere on screen (never off
## it) and fires straight up automatically.

@export var dash_speed: float = 900.0
@export var dash_duration: float = 0.14
@export var dash_cooldown: float = 0.6

var _dash_cooldown_left := 0.0
## Last direction we moved in, so a dash with no input still has a direction.
var _facing := Vector2.UP

@onready var visual: Node2D = $Visual
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var shooter: ShooterComponent = $ShooterComponent
@onready var input_component: MoveInputComponent = $MoveInputComponent
@onready var screen_clamp: ScreenClampComponent = $ScreenClampComponent
@onready var pickup_collector: PickupCollectorComponent = $PickupCollectorComponent
@onready var muzzle: Marker2D = $Muzzle
@onready var state_machine: StateMachine = $StateMachine


func _ready() -> void:
	add_to_group(&"player")
	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_died)
	pickup_collector.collected.connect(_on_upgrade_collected)
	shooter.weapon_changed.connect(_on_weapon_changed)
	# Deferred so listeners further down the tree (the HUD) are ready first.
	_on_health_changed.call_deferred(health_component.current_health, health_component.max_health)


func _physics_process(delta: float) -> void:
	_dash_cooldown_left = maxf(_dash_cooldown_left - delta, 0.0)
	shooter.try_shoot(muzzle.global_position, Vector2.UP)
	# 1) let the current state decide the velocity, 2) then move. Explicit order.
	state_machine.physics_update(delta)
	velocity_component.move(self)
	# 3) never leave the screen, even if something pushed us.
	screen_clamp.clamp_target()


func get_input_direction() -> Vector2:
	var direction := input_component.get_direction()
	if direction != Vector2.ZERO:
		_facing = direction.normalized()
	return direction


func get_dash_direction() -> Vector2:
	var direction := get_input_direction()
	return direction.normalized() if direction != Vector2.ZERO else _facing


func can_dash() -> bool:
	return _dash_cooldown_left <= 0.0


func start_dash_cooldown() -> void:
	_dash_cooldown_left = dash_cooldown


func _on_health_changed(current: int, maximum: int) -> void:
	# Translate a local signal into a global event for distant listeners.
	EventBus.player_health_changed.emit(current, maximum)


func _on_upgrade_collected(upgrade: Upgrade) -> void:
	# The upgrade knows what it changes; the ship only hands itself over.
	upgrade.apply(self)
	EventBus.upgrade_collected.emit(upgrade)


func _on_weapon_changed(weapon: Weapon, duration: float) -> void:
	EventBus.weapon_changed.emit(weapon, duration)


func _on_died() -> void:
	set_physics_process(false)
	hurtbox.set_deferred(&"monitoring", false)
	pickup_collector.set_deferred(&"monitoring", false)
	visual.hide()
	EventBus.player_died.emit()
