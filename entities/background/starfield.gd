extends Node2D
## Purely visual: dots scrolling down the screen so the ship feels like it is
## flying forward. Nothing depends on it; delete it and the game still works.

@export var star_count: int = 70
@export var min_speed: float = 30.0
@export var max_speed: float = 140.0
@export var size := Vector2(540, 960)

var _stars: Array[Vector3] = []  # x, y, speed


func _ready() -> void:
	for i in star_count:
		_stars.append(Vector3(randf() * size.x, randf() * size.y, randf_range(min_speed, max_speed)))


func _process(delta: float) -> void:
	for i in _stars.size():
		var star := _stars[i]
		star.y += star.z * delta
		if star.y > size.y:
			star = Vector3(randf() * size.x, 0.0, star.z)
		_stars[i] = star
	queue_redraw()


func _draw() -> void:
	for star in _stars:
		var brightness := remap(star.z, min_speed, max_speed, 0.25, 0.8)
		draw_rect(Rect2(star.x, star.y, 2, 2), Color(0.7, 0.8, 1.0, brightness))
