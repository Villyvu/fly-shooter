class_name Pickup
extends Area2D
## A falling capsule that carries one Upgrade. It doesn't know what the upgrade
## does; it only shows its color and icon, falls, and waits to be collected.

@export var upgrade: Upgrade
@export var fall_speed: float = 150.0
@export var sway_amount: float = 14.0

var _time := 0.0
var _start_x := 0.0

@onready var body_polygon: Polygon2D = $Visual/Body
@onready var icon_label: Label = $Visual/Icon


func _ready() -> void:
	_start_x = position.x
	if upgrade:
		body_polygon.color = upgrade.color
		icon_label.text = upgrade.icon_text


func _physics_process(delta: float) -> void:
	_time += delta
	position.y += fall_speed * delta
	position.x = _start_x + sin(_time * 3.0) * sway_amount
