# Fly Shooter

A tiny vertical shooter for **Godot 4.8**, built to practice modular game
architecture. Portrait 9:16 for phones. The game is deliberately small so the
structure is easy to see.

**Play:** open `project.godot` in Godot 4.8 and press F5.
Your ship sits at the bottom and fires automatically. Drag (or hold the mouse)
to steer, or use A/D or the arrow keys. Space dashes sideways. Enemies dive
from the top; some drop upgrades: **F** fire rate, **M** extra bullet,
**D** damage, **+** repair. Tap or press R to restart after game over.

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
data/         EnemyStats + Upgrade resource scripts, one .tres per enemy type / upgrade
entities/     Player, Enemy, Projectile, Pickup, Starfield: scenes that assemble components
systems/      Game-wide logic: enemy spawning, upgrade drops, score
ui/           HUD (only listens, never controls)
tests/        Headless tests
main.tscn     Puts it all together
```
