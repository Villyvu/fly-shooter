extends SceneTree
## Minimal test runner, no plugins needed. Run from the project folder:
##   godot --headless -s res://tests/run_tests.gd
## Components are easy to test because they don't depend on the rest of the game.

var _failures := 0
var _checks := 0


func _initialize() -> void:
	test_health_component()
	test_velocity_component()
	test_hitbox_single_hit()
	test_shooter_fan_angles()
	test_upgrades()
	test_dive_component()
	print("%d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 else 0)


func check(condition: bool, message: String) -> void:
	_checks += 1
	if not condition:
		_failures += 1
		printerr("FAIL: " + message)


func test_health_component() -> void:
	var health := HealthComponent.new()
	health.setup(3)
	var deaths := [0]
	health.died.connect(func(): deaths[0] += 1)

	health.take_damage(1)
	check(health.current_health == 2, "damage lowers health")
	health.heal(5)
	check(health.current_health == 3, "heal is capped at max")
	health.take_damage(10)
	check(health.current_health == 0, "health never goes below 0")
	check(health.is_dead(), "is_dead after reaching 0")
	health.take_damage(1)
	check(deaths[0] == 1, "died is emitted exactly once")
	health.heal(1)
	check(health.current_health == 0, "dead things can't be healed")
	health.free()


func test_velocity_component() -> void:
	var movement := VelocityComponent.new()
	movement.max_speed = 100.0
	movement.acceleration = 1000.0
	movement.accelerate_in_direction(Vector2.RIGHT, 0.05)
	check(is_equal_approx(movement.velocity.x, 50.0), "accelerates by acceleration * delta")
	movement.accelerate_in_direction(Vector2.RIGHT, 1.0)
	check(is_equal_approx(movement.velocity.length(), 100.0), "speed is capped at max_speed")
	movement.decelerate(1.0)
	check(movement.velocity == Vector2.ZERO, "decelerates to a stop")
	movement.free()


func test_hitbox_single_hit() -> void:
	var hitbox := HitboxComponent.new()
	hitbox.single_hit = true
	check(hitbox.can_hit(), "fresh hitbox can hit")
	hitbox.register_hit(null)
	check(not hitbox.can_hit(), "single-hit hitbox is spent after one hit")
	hitbox.free()


func test_shooter_fan_angles() -> void:
	var shooter := ShooterComponent.new()
	shooter.fan_degrees = 10.0
	check(shooter.get_fan_angles() == [0.0], "one bullet flies straight")
	shooter.projectiles_per_shot = 3
	check(shooter.get_fan_angles() == [-10.0, 0.0, 10.0], "three bullets fan out evenly")
	shooter.projectiles_per_shot = 2
	check(shooter.get_fan_angles() == [-5.0, 5.0], "two bullets sit either side of centre")
	shooter.free()


func test_upgrades() -> void:
	# A fake "ship": any node with the right components works. No Player needed.
	var ship := Node.new()
	var shooter := ShooterComponent.new()
	var health := HealthComponent.new()
	ship.add_child(shooter)
	ship.add_child(health)
	health.setup(3)
	health.take_damage(2)

	var fire := FireRateUpgrade.new()
	fire.multiplier = 2.0
	fire.max_shots_per_second = 10.0
	shooter.shots_per_second = 4.0
	fire.apply(ship)
	check(is_equal_approx(shooter.shots_per_second, 8.0), "fire rate upgrade multiplies")
	fire.apply(ship)
	check(is_equal_approx(shooter.shots_per_second, 10.0), "fire rate upgrade is capped")

	var multi := MultiShotUpgrade.new()
	multi.max_projectiles = 3
	for i in 5:
		multi.apply(ship)
	check(shooter.projectiles_per_shot == 3, "multi-shot upgrade adds bullets up to its cap")

	var damage := DamageUpgrade.new()
	damage.apply(ship)
	check(shooter.damage == 2, "damage upgrade adds damage")

	var repair := HealUpgrade.new()
	repair.amount = 1
	repair.apply(ship)
	check(health.current_health == 2, "repair upgrade heals")

	var lonely := Node.new()
	fire.apply(lonely)
	check(true, "upgrades do nothing (and don't crash) on nodes without the component")
	lonely.free()
	ship.free()


func test_dive_component() -> void:
	var enemy := Node2D.new()
	var target := Node2D.new()
	var dive := DiveComponent.new()
	dive.body = enemy
	dive.target = target
	dive.homing = 0.5
	dive.homing_range = 100.0
	enemy.add_child(dive)

	target.position = Vector2(0, 500)
	check(dive.get_direction().is_equal_approx(Vector2.DOWN), "dives straight down when target is below")
	target.position = Vector2(300, 500)
	var direction := dive.get_direction()
	check(direction.y > 0.0 and direction.x > 0.0, "steers toward a target on the right while still diving")
	check(is_equal_approx(direction.x, Vector2(0.5, 1.0).normalized().x), "steering is limited by homing")
	enemy.free()
	target.free()
