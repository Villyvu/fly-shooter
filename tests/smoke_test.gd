extends SceneTree
## Plays the main scene for a few seconds without a window and checks that the
## pieces talk to each other. Run: godot --headless -s res://tests/smoke_test.gd
## Note: this file is untyped on purpose. A -s script compiles before autoloads
## exist, so naming game classes here would fail on their use of EventBus.

var _frames := 0
var _score := 0
var _died := false
var _hp := -1
var _upgrades := 0
var _levels := []
var _enemy = null
var _enemy_start_distance := 0.0
var _mark := Vector3.ZERO
var _checks := {}


func _initialize() -> void:
	change_scene_to_file("res://main.tscn")


func _physics_process(_delta: float) -> bool:
	_frames += 1
	var world = current_scene.get_node_or_null("World") if current_scene else null
	var player = world.get_node("Player") if world else null
	if _frames == 2:
		var bus := root.get_node("EventBus")
		bus.score_changed.connect(func(s): _score = s)
		bus.player_died.connect(func(): _died = true)
		bus.player_health_changed.connect(func(c, _m): _hp = c)
		bus.upgrade_collected.connect(func(_u): _upgrades += 1)
		bus.difficulty_changed.connect(func(l): _levels.append(l))
	if _frames == 10:
		# The test spawns enemies itself, so random spawns don't get in the way.
		world.get_node("EnemySpawner").set_physics_process(false)
		_enemy = world.get_node("EnemySpawner").spawn_enemy()
		_enemy_start_distance = _flat_distance(_enemy, player)
		_checks["enemies spawn away from the player"] = _enemy_start_distance >= 10.0
	if _frames == 50:
		_checks["enemy walks toward the player"] = _flat_distance(_enemy, player) < _enemy_start_distance - 1.0
		_enemy.queue_free()
		_mark = player.global_position
		Input.action_press(&"move_forward")
		Input.action_press(&"move_right")
	if _frames == 80:
		Input.action_release(&"move_forward")
		Input.action_release(&"move_right")
		_checks["W walks away from the camera"] = player.global_position.z < _mark.z - 1.0
		_checks["D walks to the camera's right"] = player.global_position.x > _mark.x + 1.0
		# Turn the camera 90° to the left: now W should walk toward -X.
		player.camera_rig.look(Vector2(-PI / 2.0, 0.0))
		_mark = player.global_position
		Input.action_press(&"move_forward")
	if _frames == 110:
		Input.action_release(&"move_forward")
		_checks["movement follows the camera"] = player.global_position.x < _mark.x - 1.0
		_checks["character turns to face the aim"] = absf(angle_difference(player.visual.rotation.y, PI / 2.0)) < 0.1
		_checks["standing on the floor"] = player.is_on_floor() and absf(player.global_position.y) < 0.1
		Input.action_press(&"jump")
	if _frames == 120:
		Input.action_release(&"jump")
		_checks["Space jumps"] = player.global_position.y > 0.5
	if _frames == 170:
		_checks["gravity brings you back down"] = player.is_on_floor()
		# Face north again, stand in the open, and put a weak, frozen enemy
		# straight ahead under the crosshair.
		player.camera_rig.look(Vector2(PI / 2.0, 0.0))
		player.global_position = Vector3(0, 0, 4)
		player.velocity_component.velocity = Vector3.ZERO
		var enemy = world.get_node("EnemySpawner").spawn_enemy()
		enemy.global_position = Vector3(0.7, 0, -2)
		enemy.health_component.setup(1)
		enemy.velocity_component.max_speed = 0.0
		Input.action_press(&"shoot")
		# Drop a spread-shot power-up at the player's feet.
		var dropper = world.get_node("UpgradeDropper")
		var spread = dropper.upgrades.filter(func(u): return u.icon_text == "W")[0]
		dropper.spawn_pickup(player.global_position, spread)
	if _frames == 230:
		Input.action_release(&"shoot")
		_checks["shooting at the crosshair scores a kill"] = _score > 0
		_checks["pickup collected"] = _upgrades == 1
		_checks["spread power-up equips its weapon"] = player.shooter.weapon.projectiles_per_shot == 5
		_checks["HUD shows the weapon timer"] = current_scene.get_node("HUD").weapon_label.text.begins_with("Spread shot")
		# A ranged enemy, 10 m away: it should shoot the player with the same
		# ShooterComponent the player uses.
		_hp = player.health_component.current_health
		var stats = load("res://data/enemies/spitter.tres")
		_enemy = stats.scene.instantiate()
		_enemy.stats = stats
		world.get_node("EnemySpawner").add_child(_enemy)
		_enemy.global_position = Vector3(0, 0, -6)
		_mark = Vector3(_hp, 0, 0)
	if _frames == 330:
		_checks["spitter shoots the player"] = _hp < int(_mark.x)
		_enemy.queue_free()
		# Skip ahead 100 seconds: the difficulty should jump to level 5.
		world.get_node("DifficultyDirector").elapsed = 100.0
	if _frames == 332:
		var spawner = world.get_node("EnemySpawner")
		var enemy = spawner.spawn_enemy()
		var base = spawner.enemy_types.filter(func(t): return t.display_name == enemy.stats.display_name)[0]
		_checks["difficulty level goes up"] = _levels.has(5)
		_checks["later enemies are tougher"] = enemy.health_component.max_health > base.max_health
		_checks["later enemies are faster"] = enemy.stats.move_speed > base.move_speed
		player.health_component.setup(2)
	if _frames > 332 and _frames < 600 and not _died:
		for e in world.get_node("EnemySpawner").get_children():
			e.global_position = player.global_position
	if _frames == 600:
		_checks["player died"] = _died and paused
		print("HUD says: ", current_scene.get_node("HUD/Margin/VBox/Top/HealthLabel").text)
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		Input.parse_input_event(click)
	if _frames == 630:
		_checks["click restarts cleanly"] = not paused and player != null and player.visible
		var ok := true
		for name in _checks:
			print(("PASS  " if _checks[name] else "FAIL  ") + name)
			ok = ok and _checks[name]
		print("SMOKE ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false


func _flat_distance(a, b) -> float:
	return Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length()
