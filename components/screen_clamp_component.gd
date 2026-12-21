class_name ScreenClampComponent
extends Node
## Keeps its target inside the visible screen, `margin` px away from every edge.
##
## The owner calls clamp_target() right after moving, so the order is explicit
## (see "Explicit update order" in docs/ARCHITECTURE.md).

@export var target: Node2D
@export var margin := Vector2(16, 20)


func clamp_target() -> void:
	if target == null:
		return
	target.global_position = clamp_point(target.global_position, target.get_viewport_rect())


## Pure maths, split out so it can be tested without a viewport.
func clamp_point(point: Vector2, area: Rect2) -> Vector2:
	var inner := area.grow_individual(-margin.x, -margin.y, -margin.x, -margin.y)
	return point.clamp(inner.position, inner.end)
