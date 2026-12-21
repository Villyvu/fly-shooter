class_name Player
extends CharacterBody3D
## The player's character. It wires components together and owns the order of updates.
## Movement rules per situation live in the state scripts under states/.
##
## Third-person rules: WASD moves relative to the camera, the mouse aims, hold
## the left mouse button to shoot at whatever is under the crosshair. The body
## itself never rotates (the camera rig is a child and would spin with it);
## only Visual turns to face where you aim.

@export var dash_speed: float = 18.0
@export var dash_duration: float = 0.18
@export var dash_cooldown: float = 0.7
@export var jump_velocity: float = 8.0
## How fast the character turns to face the aim direction.
@export var turn_speed: float = 14.0

var _dash_cooldown_left := 0.0

@onready var visual: Node3D = $Visual
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var muzzle: Marker3D = $Visual/Muzzle
@onready var camera_rig: ThirdPersonCamera = $ThirdPersonCamera
@onready var velocity_component: VelocityComponent = $VelocityComponent
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var shooter: ShooterComponent = $ShooterComponent
@onready var input_component: MoveInputComponent = $MoveInputComponent
@onready var pickup_collector: PickupCollectorComponent = $PickupCollectorComponent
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
	# 1) the current state decides the ground velocity,
	state_machine.physics_update(delta)
	# 2) jumping only touches the vertical part, so it works in every state,
	if Input.is_action_just_pressed(&"jump") and is_on_floor():
		velocity_component.velocity.y = jump_velocity
	# 3) then move (with gravity), 4) turn to face the aim, 5) shoot from the new spot.
	velocity_component.move(self, delta)
	_face_aim(delta)
	if Input.is_action_pressed(&"shoot"):
		shoot()


## Fire toward the crosshair. The camera finds the point under it; the bullet
## starts at the gun. Returns true if a shot was fired.
func shoot() -> bool:
	var target := camera_rig.get_aim_point()
	return shooter.try_shoot(muzzle.global_position, muzzle.global_position.direction_to(target))


func get_input_direction() -> Vector3:
	return input_component.get_direction()


## Dash where you are steering, or forward if you are standing still.
func get_dash_direction() -> Vector3:
	var direction := get_input_direction()
	return direction.normalized() if direction != Vector3.ZERO else camera_rig.get_flat_forward()


func can_dash() -> bool:
	return _dash_cooldown_left <= 0.0


func start_dash_cooldown() -> void:
	_dash_cooldown_left = dash_cooldown


func _face_aim(delta: float) -> void:
	visual.rotation.y = lerp_angle(visual.rotation.y, camera_rig.rotation.y, minf(turn_speed * delta, 1.0))


func _on_health_changed(current: int, maximum: int) -> void:
	# Translate a local signal into a global event for distant listeners.
	EventBus.player_health_changed.emit(current, maximum)


func _on_upgrade_collected(upgrade: Upgrade) -> void:
	# The upgrade knows what it changes; the player only hands itself over.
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
