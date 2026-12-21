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
var _lane_y := 0.0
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
	if _frames == 10:
		_lane_y = world.get_node("Player").global_position.y
		# A natural spawn: above the screen, then flying down.
		_enemy = world.get_node("EnemySpawner").spawn_enemy()
		_enemy.global_position.x = 60.0
		_enemy_start_y = _enemy.global_position.y
		_checks["enemy spawns above the screen"] = _enemy_start_y < 0.0
	if _frames == 40:
		_checks["enemy flies down"] = is_instance_valid(_enemy) and _enemy.global_position.y > _enemy_start_y
		# Hold right for a while: the ship must move sideways but never up/down.
		Input.action_press(&"move_right")
	if _frames == 70:
		Input.action_release(&"move_right")
		var player = world.get_node("Player")
		_checks["ship moves right"] = player.global_position.x > 270.0
		_checks["ship stays on its line"] = absf(player.global_position.y - _lane_y) < 0.01
		# Put a weak enemy right above the ship: auto-fire should kill it.
		var enemy = world.get_node("EnemySpawner").spawn_enemy()
		enemy.global_position = player.global_position + Vector2(0, -250)
		enemy.health_component.setup(1)
		enemy.velocity_component.max_speed = 0.0
		# Drop a multi-shot pickup on the ship.
		var dropper = world.get_node("UpgradeDropper")
		var multi = dropper.upgrades.filter(func(u): return u.icon_text == "M")[0]
		dropper.spawn_pickup(player.global_position + Vector2(0, -30), multi)
	if _frames == 110:
		var player = world.get_node("Player")
		_checks["auto-fire scores a kill"] = _score > 0
		_checks["pickup collected"] = _upgrades == 1
		_checks["multi-shot applied"] = player.shooter.projectiles_per_shot == 2
		player.health_component.setup(2)
	if _frames > 110 and _frames < 400 and not _died:
		var player = world.get_node("Player")
		for e in world.get_node("EnemySpawner").get_children():
			e.global_position = player.global_position
	if _frames == 400:
		_checks["player died"] = _died and paused
		print("HUD says: ", current_scene.get_node("HUD/Margin/VBox/Top/HealthLabel").text)
		var tap := InputEventScreenTouch.new()
		tap.pressed = true
		Input.parse_input_event(tap)
	if _frames == 430:
		_checks["tap restarts cleanly"] = not paused and world.get_node("Player").visible
		var ok := true
		for name in _checks:
			print(("PASS  " if _checks[name] else "FAIL  ") + name)
			ok = ok and _checks[name]
		print("SMOKE ", "PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false
