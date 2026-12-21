# Fly Shooter

A tiny **third-person arena shooter** for **Godot 4.8**, built to practice
modular game architecture. The game is deliberately small so the structure is
easy to see.

**Play:** open `project.godot` in Godot 4.8 and press F5.

| Input | Does |
|---|---|
| WASD / arrow keys | move, relative to where the camera looks |
| Mouse | aim (the mouse is captured; **Esc** frees it, a click captures it again) |
| Left mouse button (hold) | shoot at whatever is under the crosshair |
| Space | jump |
| Shift | dash (a short burst with no damage taken) |
| R or click | restart after game over |

Enemies appear around the arena, away from you, and get tougher every 20
seconds (the HUD shows the level). Slimes, Runners and Brutes chase you;
**Spitters** (purple) keep their distance and shoot slow purple blobs. Use the
pillars and low walls as cover: bullets stop at walls. Some enemies drop
floating crystals:

* **Stat ups (permanent):** **D** damage, **F** fire rate, **S** move speed, **+** repair.
* **Weapon power-ups (8 seconds, spinning ring):** **W** spread shot,
  **R** rapid fire, **H** heavy cannon. Your stat ups still count while they are active.

Crystals blink and disappear after 15 seconds if you don't grab them.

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
              shooting, flash, input, pickup collecting, lifetime)
  camera/         Third-person camera rig (mouse look, spring arm, crosshair aiming)
  state_machine/  Generic state machine + base State
data/         EnemyStats, Weapon and Upgrade resource scripts, one .tres per enemy type /
              weapon / upgrade
entities/     Player, Enemy (melee + ranged), Projectile, Pickup, arena floor shader
systems/      Game-wide logic: difficulty, enemy spawning, upgrade drops, score
ui/           HUD and crosshair (only listen, never control)
tests/        Headless tests
main.tscn     The arena: floor, walls, cover, light, and all the systems
```

## Coordinates in 3D

Y is up, the floor is the XZ plane at y = 0, and Godot's "forward" is **-Z**.
Distances are in metres: the arena is 40 × 40 m, the player runs at 7 m/s.
