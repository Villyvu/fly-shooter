extends SceneTree
## Plays the main scene for a few seconds without a window and checks that the
## pieces talk to each other. Run: godot --headless -s res://tests/smoke_test.gd
## Note: this file is untyped on purpose. A -s script compiles before autoloads
## exist, so naming game classes here would fail on their use of EventBus.

var _frames := 0
var _score := 0
var _died := false
var _hp := -1


func _initialize() -> void:
	change_scene_to_file("res://main.tscn")


func _physics_process(_delta: float) -> bool:
	_frames += 1
	if _frames == 2:
		var bus := root.get_node("EventBus")
		bus.score_changed.connect(func(s): _score = s)
		bus.player_died.connect(func(): _died = true)
		bus.player_health_changed.connect(func(c, _m): _hp = c)
	if _frames == 30:
		# Fire a bullet straight at a freshly spawned enemy.
		var spawner = current_scene.get_node("World/EnemySpawner")
		print("enemy types loaded: ", spawner.enemy_types.size())
		var player = current_scene.get_node("World/Player")
		var enemy = spawner.spawn_enemy()
		enemy.global_position = player.global_position + Vector2(150, 0)
		enemy.health_component.setup(1)
		var bullet = player.shooter.projectile_scene.instantiate()
		bullet.direction = Vector2.RIGHT
		current_scene.add_child(bullet)
		bullet.global_position = player.global_position + Vector2(100, 0)
	if _frames == 60:
		print("score after shooting one enemy: ", _score)
		# Park an enemy on the player until they die.
		var player = current_scene.get_node("World/Player")
		player.health_component.setup(2)
	if _frames > 60 and _frames < 400 and not _died:
		var spawner = current_scene.get_node("World/EnemySpawner")
		var player = current_scene.get_node("World/Player")
		for e in spawner.get_children():
			e.global_position = player.global_position
	if _frames == 400:
		print("player died: ", _died, "  hp: ", _hp, "  paused: ", paused)
		print("enemies alive: ", current_scene.get_node("World/EnemySpawner").get_child_count())
		print("HUD says: ", current_scene.get_node("HUD/Margin/VBox/HealthLabel").text)
		var restart := InputEventAction.new()
		restart.action = &"restart"
		restart.pressed = true
		Input.parse_input_event(restart)
	if _frames == 430:
		var restarted: bool = not paused and current_scene.get_node("World/Player").visible
		print("restarted cleanly: ", restarted)
		var ok := _score > 0 and _died and restarted
		print("SMOKE ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false
