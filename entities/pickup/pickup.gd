class_name Pickup
extends Area3D
## A floating crystal that carries one Upgrade. It doesn't know what the upgrade
## does; it only shows its color and icon, bobs and spins, and waits to be
## collected. Temporary power-ups get a spinning ring so you can tell them apart.
## A LifetimeComponent removes it if nobody comes to get it; it blinks first.

@export var upgrade: Upgrade
@export var bob_height: float = 0.2
@export var spin_speed: float = 2.0

var _time := 0.0
var _blinking := false

@onready var visual: Node3D = $Visual
@onready var body_mesh: MeshInstance3D = $Visual/Body
@onready var icon_label: Label3D = $Visual/Icon
@onready var ring: MeshInstance3D = $Visual/Ring
@onready var lifetime: LifetimeComponent = $LifetimeComponent


func _ready() -> void:
	lifetime.expiring.connect(func() -> void: _blinking = true)
	if upgrade:
		var material := StandardMaterial3D.new()
		material.albedo_color = upgrade.color
		material.emission_enabled = true
		material.emission = upgrade.color
		material.emission_energy_multiplier = 0.6
		body_mesh.material_override = material
		icon_label.text = upgrade.icon_text
		ring.visible = upgrade.is_temporary()
		ring.material_override = material


func _physics_process(delta: float) -> void:
	_time += delta
	visual.position.y = sin(_time * 3.0) * bob_height
	body_mesh.rotation.y += spin_speed * delta
	ring.rotation.z += spin_speed * 1.5 * delta
	if _blinking:
		visual.visible = fmod(_time, 0.25) < 0.15
