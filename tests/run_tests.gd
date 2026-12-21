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
	test_weapon_fan_angles()
	test_stats_combine_with_weapon()
	test_upgrades()
	test_weapon_power_up()
	test_screen_clamp()
	test_enemy_scaling()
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


func test_weapon_fan_angles() -> void:
	var weapon := Weapon.new()
	weapon.fan_degrees = 10.0
	check(weapon.get_fan_angles() == [0.0], "one bullet flies straight")
	weapon.projectiles_per_shot = 3
	check(weapon.get_fan_angles() == [-10.0, 0.0, 10.0], "three bullets fan out evenly")
	weapon.projectiles_per_shot = 2
	check(weapon.get_fan_angles() == [-5.0, 5.0], "two bullets sit either side of centre")


func test_stats_combine_with_weapon() -> void:
	var shooter := ShooterComponent.new()
	var blaster := Weapon.new()
	blaster.shots_per_second = 4.0
	shooter.default_weapon = blaster
	shooter.reset_weapon()
	shooter.base_damage = 2
	shooter.fire_rate_multiplier = 1.5
	check(is_equal_approx(shooter.get_shots_per_second(), 6.0), "fire-rate stat multiplies the weapon's rate")
	var heavy := Weapon.new()
	heavy.damage_multiplier = 3.0
	shooter.equip_weapon(heavy, 5.0)
	check(shooter.get_damage() == 6, "damage stat is scaled by the weapon's multiplier")
	shooter.free()


func test_upgrades() -> void:
	# A fake "ship": any node with the right components works. No Player needed.
	var ship := Node.new()
	var shooter := ShooterComponent.new()
	var health := HealthComponent.new()
	var movement := VelocityComponent.new()
	ship.add_child(shooter)
	ship.add_child(health)
	ship.add_child(movement)
	shooter.default_weapon = Weapon.new()
	shooter.reset_weapon()
	health.setup(3)
	health.take_damage(2)

	var fire := FireRateUpgrade.new()
	fire.multiplier = 2.0
	fire.max_multiplier = 3.0
	fire.apply(ship)
	check(is_equal_approx(shooter.fire_rate_multiplier, 2.0), "fire rate upgrade multiplies")
	fire.apply(ship)
	check(is_equal_approx(shooter.fire_rate_multiplier, 3.0), "fire rate upgrade is capped")

	var damage := DamageUpgrade.new()
	damage.apply(ship)
	check(shooter.base_damage == 2, "damage upgrade adds damage")

	movement.max_speed = 300.0
	movement.acceleration = 3000.0
	var speed := MoveSpeedUpgrade.new()
	speed.extra_speed = 60.0
	speed.max_speed = 400.0
	speed.apply(ship)
	check(is_equal_approx(movement.max_speed, 360.0), "speed upgrade adds speed")
	check(is_equal_approx(movement.acceleration, 3600.0), "speed upgrade keeps acceleration in proportion")
	speed.apply(ship)
	check(is_equal_approx(movement.max_speed, 400.0), "speed upgrade is capped")

	var repair := HealUpgrade.new()
	repair.amount = 1
	repair.apply(ship)
	check(health.current_health == 2, "repair upgrade heals")

	check(not fire.is_temporary(), "stat ups are permanent")

	var lonely := Node.new()
	fire.apply(lonely)
	check(true, "upgrades do nothing (and don't crash) on nodes without the component")
	lonely.free()
	ship.free()


func test_weapon_power_up() -> void:
	var ship := Node.new()
	var shooter := ShooterComponent.new()
	ship.add_child(shooter)
	var blaster := Weapon.new()
	shooter.default_weapon = blaster
	shooter.reset_weapon()

	var spread := Weapon.new()
	spread.projectiles_per_shot = 5
	var power := WeaponPowerUp.new()
	power.weapon = spread
	power.duration = 1.0
	check(power.is_temporary(), "weapon power-ups are temporary")
	power.apply(ship)
	check(shooter.weapon == spread, "power-up equips its weapon")
	shooter._physics_process(0.6)
	check(shooter.weapon == spread, "weapon lasts until the timer runs out")
	shooter._physics_process(0.6)
	check(shooter.weapon == blaster, "then the default weapon comes back")
	ship.free()


func test_screen_clamp() -> void:
	var clamp := ScreenClampComponent.new()
	clamp.margin = Vector2(10, 20)
	var area := Rect2(0, 0, 540, 960)
	check(clamp.clamp_point(Vector2(100, 100), area) == Vector2(100, 100), "points inside are untouched")
	check(clamp.clamp_point(Vector2(-50, 2000), area) == Vector2(10, 940), "points outside are pulled in by the margin")
	clamp.free()


func test_enemy_scaling() -> void:
	var stats := EnemyStats.new()
	stats.max_health = 4
	stats.move_speed = 100.0
	stats.score_value = 10
	var tough := stats.scaled(2.5, 1.2)
	check(tough.max_health == 10, "scaled enemies have more health")
	check(is_equal_approx(tough.move_speed, 120.0), "scaled enemies are faster")
	check(tough.score_value == 25, "scaled enemies are worth more")
	check(stats.max_health == 4, "the original stats are left alone")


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
