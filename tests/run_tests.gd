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
