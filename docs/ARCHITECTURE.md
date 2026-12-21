# How Modular Arena is built

Every idea below exists to answer one question: **"If I change this, what else breaks?"**
Good architecture keeps that answer as short as possible.

## 1. Composition: entities are assembled from components

Open `entities/enemy/enemy.tscn`. An enemy is a `CharacterBody2D` with child nodes:

| Component | Job | Knows about |
|---|---|---|
| HealthComponent | stores HP, emits `damaged`, `died` | nothing |
| VelocityComponent | smooth acceleration movement | nothing |
| ChaseComponent | decides *where* to go | a VelocityComponent |
| HurtboxComponent | receives hits | a HealthComponent |
| HitboxComponent (ContactHitbox) | deals damage | nothing |
| HitFlashComponent | visual feedback | a HealthComponent, a visual |

The player reuses four of those same scripts. Nothing in `components/` says
"player" or "enemy". That is the test of a good component: **could you drop it
on a crate, a turret or a boss without editing it?**

Why not inheritance (`class Enemy extends Character extends Entity`)? Because
real games mix features unevenly: a breakable crate needs health but not
movement, a bullet needs a hitbox but not health. Deep inheritance forces you to
pick one family tree. Components let you mix freely.

## 2. "Call down, signal up"

* A parent may **call methods** on its children (`player.gd` calls `shooter.try_shoot()`).
* A child **emits signals** and does not care who listens (`HealthComponent.died`).

So components never reach upward with `get_parent()`. When a component needs
another node, it gets it through an `@export` that you wire in the editor
(`HurtboxComponent.health_component`). Dependencies are visible in the
Inspector instead of hidden in code.

## 3. Event bus for far-apart systems (`autoload/event_bus.gd`)

An enemy dying should raise the score and update the HUD, but the enemy should
not know a score or HUD exists. So the enemy emits `EventBus.enemy_died`,
`ScoreKeeper` listens and emits `EventBus.score_changed`, and the HUD listens to that.

Delete the HUD and the game still runs. Add a sound system later and it just
listens to `enemy_died` too, without touching enemy code.

Use it sparingly: every signal on the bus is a global dependency. Rule of
thumb: **local signal if the nodes are in the same scene, event bus if they are not.**
`player.gd` shows the bridge: it turns its local `health_changed` into a global
`player_health_changed`.

## 4. Data-driven design with Resources (`data/`)

`EnemyStats` is a `Resource`: a bag of numbers and colors. The three enemy
types (Slime, Runner, Brute) are three `.tres` files, and they all share one
`enemy.tscn`. A new enemy type is a new file made in the editor, no code.
Separating **behaviour (code)** from **content (data)** is one of the most
transferable habits in software.

## 5. State machine (`components/state_machine/`, `entities/player/states/`)

The player has three states: Idle, Move, Dash. Each is a small script with
`enter()`, `exit()` and `physics_update()`. Dash shows why this helps: it turns
invulnerability on in `enter()` and off in `exit()`, so there is exactly one
place to look if the player ever gets stuck invulnerable.

States only *request* a switch (`request(&"dash")`); the machine performs it.
One owner of "what state are we in" means no two scripts fight over it.

## 6. Collision layers instead of if-statements

Project Settings > Layer Names: `world`, `player`, `enemy`, `player_attacks`, `enemy_attacks`.

* Bullet hitbox is on `player_attacks`; enemy hurtboxes look at `player_attacks`.
* Enemy contact hitbox is on `enemy_attacks`; the player hurtbox looks at `enemy_attacks`.

So "bullets can't hurt the player" is configuration, not code. Friendly fire
would be one checkbox.

## 7. Explicit update order

`player.gd` runs `state_machine.physics_update()` and *then*
`velocity_component.move()`. Godot's default order (parents before children) is
easy to forget, so when order matters, one script calls the others in sequence.

## 8. Testable pieces (`tests/`)

Because `HealthComponent` doesn't depend on anything, it can be tested in a
few lines with no scene. If something is hard to test, that is usually a sign
it knows about too many other things.

## A word of caution

Architecture is a tool, not the goal. This project is "over-structured" on
purpose so you can see the patterns. In your own games, start simple and pull
code into a component **the second or third time you need it**, not before.

## Exercises (roughly easy to hard)

1. **New enemy, no code:** duplicate `data/enemies/runner.tres`, tweak it, and add it to `EnemySpawner.enemy_types` in `main.tscn`.
2. **Health pickup:** a new `Area2D` scene that calls `heal()` on the player's HealthComponent when touched. Which components can you reuse?
3. **Death sound / particles:** react to `EventBus.enemy_died` from a new node. You should not need to edit `enemy.gd`.
4. **Shooting enemy:** give an enemy a `ShooterComponent` and a projectile whose hitbox is on `enemy_attacks`.
5. **New AI brain:** write `KeepDistanceComponent` that steers toward the player until 200px away, then backs off. Swap it in for ChaseComponent on a new enemy type.
6. **Knockback:** add `knockback` to HitboxComponent and apply it in HurtboxComponent. Notice how few files change.
7. **Weapon data:** move fire rate, spread and damage into a `WeaponStats` resource, like `EnemyStats`.
8. **Write a test** for your KeepDistanceComponent or WeaponStats in `tests/run_tests.gd`.
