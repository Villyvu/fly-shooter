class_name HitFlashComponent
extends Node
## Makes a mesh flash white when its HealthComponent takes damage.
##
## A pure "feedback" component: remove it and the game still works, it just
## feels worse. That is a good sign the responsibilities are separated.
##
## It draws a white overlay on top of the target's own material and fades it
## out, so it works on any mesh whatever color or material it already has.

@export var health_component: HealthComponent
@export var target: GeometryInstance3D
@export var flash_color: Color = Color(1, 1, 1, 0.85)
@export var duration: float = 0.12

var _overlay: StandardMaterial3D
var _tween: Tween


func _ready() -> void:
	if health_component:
		health_component.damaged.connect(_on_damaged)
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay.albedo_color = Color(flash_color, 0.0)


func _on_damaged(_amount: int) -> void:
	if target == null:
		return
	if _tween:
		_tween.kill()
	target.material_overlay = _overlay
	_overlay.albedo_color = flash_color
	_tween = create_tween()
	_tween.tween_property(_overlay, "albedo_color:a", 0.0, duration)
	_tween.tween_callback(func() -> void: target.material_overlay = null)
