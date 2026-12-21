# Fly Shooter

A tiny vertical shooter for **Godot 4.8**, built to practice modular game
architecture. Portrait 9:16 for phones. The game is deliberately small so the
structure is easy to see.

**Play:** open `project.godot` in Godot 4.8 and press F5.
Your ship flies anywhere on screen and fires automatically. Drag (or hold the
mouse) to steer, or use WASD or the arrow keys. Space dashes. Enemies dive from
the top and get tougher every 20 seconds (the HUD shows the level). Some drop
pickups:

* **Stat ups (permanent):** **D** damage, **F** fire rate, **S** move speed, **+** repair.
* **Weapon power-ups (8 seconds, spinning ring):** **W** spread shot,
  **R** rapid fire, **H** heavy cannon. Your stat ups still count while they are active.

Tap or press R to restart after game over.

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
components/   Reusable building blocks (health, hitbox, hurtbox, movement, AI brains,
              shooting, flash, input, pickup collecting, off-screen cleanup)
  state_machine/  Generic state machine + base State
data/         EnemyStats, Weapon and Upgrade resource scripts, one .tres per enemy type /
              weapon / upgrade
entities/     Player, Enemy, Projectile, Pickup, Starfield: scenes that assemble components
systems/      Game-wide logic: difficulty, enemy spawning, upgrade drops, score
ui/           HUD (only listens, never controls)
tests/        Headless tests
main.tscn     Puts it all together
```
