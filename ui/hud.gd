extends CanvasLayer
## The HUD only LISTENS. It never reaches into the player or the score keeper,
## so you can redesign it freely or delete it without breaking gameplay.

@onready var score_label: Label = %ScoreLabel
@onready var health_label: Label = %HealthLabel
@onready var weapon_label: Label = %WeaponLabel
@onready var level_label: Label = %LevelLabel
@onready var upgrade_label: Label = %UpgradeLabel
@onready var game_over_label: Label = %GameOverLabel

var _upgrade_tween: Tween
var _weapon_name := "Blaster"
## The HUD runs its own countdown from the duration in the event, so it never
## has to ask the shooter how much time is left.
var _weapon_time_left := 0.0


func _ready() -> void:
	game_over_label.hide()
	upgrade_label.modulate.a = 0.0
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.player_health_changed.connect(_on_player_health_changed)
	EventBus.upgrade_collected.connect(_on_upgrade_collected)
	EventBus.weapon_changed.connect(_on_weapon_changed)
	EventBus.difficulty_changed.connect(_on_difficulty_changed)
	EventBus.player_died.connect(_on_player_died)


func _process(delta: float) -> void:
	if _weapon_time_left > 0.0:
		_weapon_time_left = maxf(_weapon_time_left - delta, 0.0)
		weapon_label.text = "%s  %.1fs" % [_weapon_name, _weapon_time_left]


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


func _on_weapon_changed(weapon: Weapon, duration: float) -> void:
	_weapon_name = weapon.display_name
	_weapon_time_left = duration
	weapon_label.text = _weapon_name
	weapon_label.modulate = weapon.color


func _on_difficulty_changed(level: int) -> void:
	# Shown counting from 1, stored counting from 0.
	level_label.text = "Level %d" % (level + 1)


func _on_player_died() -> void:
	game_over_label.show()
