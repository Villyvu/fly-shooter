# Modular Arena

A tiny top-down arena shooter for **Godot 4.8**, built to practice modular game
architecture. The game is deliberately small so the structure is easy to see.

**Play:** open `project.godot` in Godot 4.8 and press F5.
WASD / arrows move, mouse aims, hold left click to shoot, Space dashes, R restarts after game over.

**Tests** (from this folder, with `godot` on your PATH):

```
godot --headless --path . -s res://tests/run_tests.gd    # unit tests for components
godot --headless --path . -s res://tests/smoke_test.gd   # plays the game for a few seconds
```

Read [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) next. It explains each pattern,
why it is there, and ends with exercises.

## Folder map

```
autoload/     EventBus: global signals for far-apart systems
components/   Reusable building blocks (health, hitbox, hurtbox, movement, AI, shooting, flash)
  state_machine/  Generic state machine + base State
data/         EnemyStats resource script + one .tres per enemy type
entities/     Player, Enemy, Projectile: scenes that assemble components
systems/      Game-wide logic: spawning, score
ui/           HUD (only listens, never controls)
tests/        Headless tests
main.tscn     Puts it all together
```
