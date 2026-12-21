extends CanvasLayer
## The HUD only LISTENS. It never reaches into the player or the score keeper,
## so you can redesign it freely or delete it without breaking gameplay.

@onready var score_label: Label = %ScoreLabel
@onready var health_label: Label = %HealthLabel
@onready var upgrade_label: Label = %UpgradeLabel
@onready var game_over_label: Label = %GameOverLabel

var _upgrade_tween: Tween


func _ready() -> void:
	game_over_label.hide()
	upgrade_label.modulate.a = 0.0
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.player_health_changed.connect(_on_player_health_changed)
	EventBus.upgrade_collected.connect(_on_upgrade_collected)
	EventBus.player_died.connect(_on_player_died)


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score


func _on_player_health_changed(current: int, maximum: int) -> void:
	health_label.text = "HP: %d / %d" % [current, maximum]


func _on_upgrade_collected(upgrade: Upgrade) -> void:
	upgrade_label.text = upgrade.display_name + "!"
	upgrade_label.modulate = Color(upgrade.color, 1.0)
	if _upgrade_tween:
		_upgrade_tween.kill()
	_upgrade_tween = create_tween()
	_upgrade_tween.tween_interval(0.6)
	_upgrade_tween.tween_property(upgrade_label, "modulate:a", 0.0, 0.5)


func _on_player_died() -> void:
	game_over_label.show()
