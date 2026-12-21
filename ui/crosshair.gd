extends Control
## Draws the crosshair in the middle of the screen. The camera's aim ray goes
## through exactly this point, so bullets land where it points.

@export var color: Color = Color(1, 1, 1, 0.85)
@export var gap: float = 5.0
@export var length: float = 9.0
@export var thickness: float = 2.0


func _draw() -> void:
	var c := size / 2.0
	for dir: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(c + dir * gap, c + dir * (gap + length), color, thickness, true)
	draw_circle(c, 1.5, color)
