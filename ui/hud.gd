extends CanvasLayer
## The HUD only LISTENS. It never reaches into the player or the score keeper,
## so you can redesign it freely or delete it without breaking gameplay.

@onready var score_label: Label = %ScoreLabel
@onready var health_label: Label = %HealthLabel
@onready var game_over_label: Label = %GameOverLabel


func _ready() -> void:
	game_over_label.hide()
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.player_health_changed.connect(_on_player_health_changed)
	EventBus.player_died.connect(_on_player_died)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_player_health_changed(current: int, maximum: int) -> void:
	health_label.text = "HP: %d / %d" % [current, maximum]


func _on_player_died() -> void:
	game_over_label.show()
