# How Fly Shooter is built

Every idea below exists to answer one question: **"If I change this, what else breaks?"**
Good architecture keeps that answer as short as possible.

## 1. Composition: entities are assembled from components

Open `entities/enemy/enemy.tscn`. An enemy is a `CharacterBody2D` with child nodes:

| Component | Job | Knows about |
|---|---|---|
| HealthComponent | stores HP, emits `damaged`, `died` | nothing |
| VelocityComponent | smooth acceleration movement | nothing |
| DiveComponent | decides *where* to go (down, drifting toward the ship) | a VelocityComponent |
| HurtboxComponent | receives hits | a HealthComponent |
| HitboxComponent (ContactHitbox) | deals damage | nothing |
| HitFlashComponent | visual feedback | a HealthComponent, a visual |
| DespawnOffscreenComponent | removes it once it leaves the screen | a target node |

The player reuses four of those same scripts, and pickups reuse
DespawnOffscreenComponent. Nothing in `components/` says
"player" or "enemy". That is the test of a good component: **could you drop it
on a crate, a turret or a boss without editing it?**

Why not inheritance (`class Enemy extends Character extends Entity`)? Because
real games mix features unevenly: a breakable crate needs health but not
movement, a bullet needs a hitbox but not health. Deep inheritance forces you to
pick one family tree. Components let you mix freely.

**Swap the brain, keep the body.** The game started as a top-down arena where
enemies used `ChaseComponent` (fly straight at the player). Turning it into a
vertical shooter meant writing `DiveComponent` (always fly down, drift toward
the ship) and swapping one node in `enemy.tscn`. `enemy.gd`, health, hitboxes
and the stats files did not change at all. `ChaseComponent` is still in
`components/` for a future enemy type.

The same idea applies to the player: `HorizontalInputComponent` turns keyboard
and touch into one number between -1 and 1. The ship only asks "which way?",
so gamepad or tilt controls would be a change to that one file.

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

## 5. Upgrades: the strategy pattern with Resources (`data/upgrade.gd`, `data/upgrades/`)

Upgrades show the next step after EnemyStats. EnemyStats is *only* data.
An upgrade is data **plus one bit of behaviour**: `Upgrade` is a base Resource
with an `apply(target)` method, and each kind of upgrade is a tiny subclass
(`FireRateUpgrade`, `MultiShotUpgrade`, `DamageUpgrade`, `HealUpgrade`) that
overrides it. Each one is also a `.tres` file, so its numbers and how often it
drops (`drop_weight`) are tuned in the Inspector.

Follow one pickup through the game and notice who knows what:

1. An enemy dies and emits `EventBus.enemy_died`. It knows nothing about drops.
2. `UpgradeDropper` (a system, next to ScoreKeeper) hears it, rolls
   `drop_chance`, picks a weighted random `Upgrade` and spawns a `Pickup`.
3. `Pickup` falls and shows the upgrade's color and icon. It doesn't know what it does.
4. The player's `PickupCollectorComponent` overlaps it and emits `collected(upgrade)`.
5. `player.gd` calls `upgrade.apply(self)` and emits `EventBus.upgrade_collected`.
6. `FireRateUpgrade.apply()` finds the ShooterComponent and changes `shots_per_second`.
   The HUD hears the event and shows "Fire rate up!".

Only step 6 is specific to one upgrade. A new upgrade (shield, faster
bullets, a magnet) is one new subclass plus one `.tres` added to
`UpgradeDropper.upgrades` in `main.tscn`. Nothing in steps 1 to 5 changes.
That is the **open/closed principle**: open for extension, closed for modification.

Upgrades find components with `Upgrade.find_component(target, ShooterComponent)`
instead of requiring a `Player`. So they work on anything that has the right
component (the tests use a plain `Node`), and do nothing on things that don't.

## 6. State machine (`components/state_machine/`, `entities/player/states/`)

The player has three states: Idle, Move, Dash (a quick sideways burst). Each is a small script with
`enter()`, `exit()` and `physics_update()`. Dash shows why this helps: it turns
invulnerability on in `enter()` and off in `exit()`, so there is exactly one
place to look if the player ever gets stuck invulnerable.

States only *request* a switch (`request(&"dash")`); the machine performs it.
One owner of "what state are we in" means no two scripts fight over it.

## 7. Collision layers instead of if-statements

Project Settings > Layer Names: `world`, `player`, `enemy`, `player_attacks`, `enemy_attacks`.

* Bullet hitbox is on `player_attacks`; enemy hurtboxes look at `player_attacks`.
* Enemy contact hitbox is on `enemy_attacks`; the player hurtbox looks at `enemy_attacks`.
* Pickups are on `pickups`; only the player's PickupCollectorComponent looks at it,
  so enemies and bullets fly straight through them.

So "bullets can't hurt the player" is configuration, not code. Friendly fire
would be one checkbox.

## 8. Explicit update order

`player.gd` runs `state_machine.physics_update()` and *then*
`velocity_component.move()`, then snaps the ship back onto its line near the
bottom of the screen. Godot's default order (parents before children) is
easy to forget, so when order matters, one script calls the others in sequence.

## 9. Testable pieces (`tests/`)

Because `HealthComponent` doesn't depend on anything, it can be tested in a
few lines with no scene. If something is hard to test, that is usually a sign
it knows about too many other things.

## A word of caution

Architecture is a tool, not the goal. This project is "over-structured" on
purpose so you can see the patterns. In your own games, start simple and pull
code into a component **the second or third time you need it**, not before.

## Exercises (roughly easy to hard)

1. **New enemy, no code:** duplicate `data/enemies/runner.tres`, tweak it, and add it to `EnemySpawner.enemy_types` in `main.tscn`.
2. **Tune the drops, no code:** change `drop_weight` in `data/upgrades/*.tres` or `drop_chance` on UpgradeDropper.
3. **New upgrade:** write `BulletSpeedUpgrade` (hint: ShooterComponent would need a `projectile_speed` it passes to each Projectile, like `damage`). Add a `.tres` for it. Count how many existing files you had to touch.
4. **Death sound / particles:** react to `EventBus.enemy_died` from a new node. You should not need to edit `enemy.gd`.
5. **Zig-zag enemy:** write `ZigZagComponent`, a brain that dives while swinging left and right. Make a new enemy scene that uses it instead of DiveComponent.
6. **Shooting enemy:** give an enemy a `ShooterComponent` aimed `Vector2.DOWN` and a projectile whose hitbox is on `enemy_attacks`.
7. **Shield upgrade:** an upgrade that makes the ship's hurtbox ignore the next hit. Where should "has a shield" live: in the upgrade, the player, or a new component?
8. **Weapon data:** move fire rate, bullets per shot and damage into a `WeaponStats` resource, like `EnemyStats`. How do upgrades change then?
9. **Write a test** for whatever you built in `tests/run_tests.gd`.
