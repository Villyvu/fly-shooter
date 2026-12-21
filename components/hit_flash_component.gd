class_name HitFlashComponent
extends Node
## Makes a visual flash bright when its HealthComponent takes damage.
##
## A pure "feedback" component: remove it and the game still works, it just
## feels worse. That is a good sign the responsibilities are separated.

@export var health_component: HealthComponent
@export var target: CanvasItem
@export var flash_strength: float = 3.0
@export var duration: float = 0.12

var _tween: Tween


func _ready() -> void:
	if health_component:
		health_component.damaged.connect(_on_damaged)


func _on_damaged(_amount: int) -> void:
	if target == null:
		return
	if _tween:
		_tween.kill()
	target.modulate = Color(flash_strength, flash_strength, flash_strength)
	_tween = create_tween()
	_tween.tween_property(target, "modulate", Color.WHITE, duration)
