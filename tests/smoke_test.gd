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
var _start_pos := Vector2.ZERO
var _weapons := []
var _levels := []
var _enemy = null
var _enemy_start_y := 0.0
var _checks := {}


func _initialize() -> void:
	change_scene_to_file("res://main.tscn")


func _physics_process(_delta: float) -> bool:
	_frames += 1
	var world = current_scene.get_node_or_null("World") if current_scene else null
	if _frames == 2:
		var bus := root.get_node("EventBus")
		bus.score_changed.connect(func(s): _score = s)
		bus.player_died.connect(func(): _died = true)
		bus.player_health_changed.connect(func(c, _m): _hp = c)
		bus.upgrade_collected.connect(func(_u): _upgrades += 1)
		bus.weapon_changed.connect(func(w, _d): _weapons.append(w.display_name))
		bus.difficulty_changed.connect(func(l): _levels.append(l))
	if _frames == 10:
		_start_pos = world.get_node("Player").global_position
		# A natural spawn: above the screen, then flying down.
		_enemy = world.get_node("EnemySpawner").spawn_enemy()
		_enemy.global_position.x = 60.0
		_enemy_start_y = _enemy.global_position.y
		_checks["enemy spawns above the screen"] = _enemy_start_y < 0.0
	if _frames == 40:
		_checks["enemy flies down"] = is_instance_valid(_enemy) and _enemy.global_position.y > _enemy_start_y
		# Fly up and right at the same time: free movement in both axes.
		Input.action_press(&"move_right")
		Input.action_press(&"move_up")
	if _frames == 70:
		Input.action_release(&"move_right")
		Input.action_release(&"move_up")
		var player = world.get_node("Player")
		_checks["ship moves right"] = player.global_position.x > _start_pos.x + 20.0
		_checks["ship moves up"] = player.global_position.y < _start_pos.y - 20.0
		# Fly down for a long time: the ship must stop at the bottom edge.
		Input.action_press(&"move_down")
	if _frames == 150:
		Input.action_release(&"move_down")
		var player = world.get_node("Player")
		var bottom = player.get_viewport_rect().end.y
		_checks["ship stays on screen"] = player.global_position.y <= bottom and player.global_position.y > bottom - 40.0
		player.global_position = _start_pos
		player.velocity_component.velocity = Vector2.ZERO
		# Put a weak enemy right above the ship: auto-fire should kill it.
		var enemy = world.get_node("EnemySpawner").spawn_enemy()
		enemy.global_position = player.global_position + Vector2(0, -250)
		enemy.health_component.setup(1)
		enemy.velocity_component.max_speed = 0.0
		# Drop a spread-shot power-up on the ship.
		var dropper = world.get_node("UpgradeDropper")
		var spread = dropper.upgrades.filter(func(u): return u.icon_text == "W")[0]
		dropper.spawn_pickup(player.global_position + Vector2(0, -30), spread)
	if _frames == 190:
		var player = world.get_node("Player")
		_checks["auto-fire scores a kill"] = _score > 0
		_checks["pickup collected"] = _upgrades == 1
		_checks["spread power-up equips its weapon"] = player.shooter.weapon.projectiles_per_shot == 5
		_checks["HUD shows the weapon timer"] = current_scene.get_node("HUD").weapon_label.text.begins_with("Spread shot")
		# Skip ahead 100 seconds: the difficulty should jump to level 5.
		world.get_node("DifficultyDirector").elapsed = 100.0
	if _frames == 192:
		var spawner = world.get_node("EnemySpawner")
		var enemy = spawner.spawn_enemy()
		var base = spawner.enemy_types.filter(func(t): return t.display_name == enemy.stats.display_name)[0]
		_checks["difficulty level goes up"] = _levels.has(5)
		_checks["later enemies are tougher"] = enemy.health_component.max_health > base.max_health
		_checks["later enemies are faster"] = enemy.stats.move_speed > base.move_speed
		world.get_node("Player").health_component.setup(2)
	if _frames > 190 and _frames < 480 and not _died:
		var player = world.get_node("Player")
		for e in world.get_node("EnemySpawner").get_children():
			e.global_position = player.global_position
	if _frames == 480:
		_checks["player died"] = _died and paused
		print("HUD says: ", current_scene.get_node("HUD/Margin/VBox/Top/HealthLabel").text)
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		Input.parse_input_event(tap)
	if _frames == 510:
		_checks["tap restarts cleanly"] = not paused and world.get_node("Player").visible
		var ok := true
		for name in _checks:
			print(("PASS  " if _checks[name] else "FAIL  ") + name)
			ok = ok and _checks[name]
		print("SMOKE ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false
