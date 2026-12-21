# How Fly Shooter is built

Every idea below exists to answer one question: **"If I change this, what else breaks?"**
Good architecture keeps that answer as short as possible.

## 1. Composition: entities are assembled from components

Open `entities/enemy/enemy.tscn`. An enemy is a `CharacterBody3D` with child nodes:

| Component | Job | Knows about |
|---|---|---|
| HealthComponent | stores HP, emits `damaged`, `died` | nothing |
| VelocityComponent | smooth acceleration movement + gravity | nothing |
| ChaseComponent | decides *where* to go (straight at the player) | a VelocityComponent |
| HurtboxComponent | receives hits | a HealthComponent |
| HitboxComponent (ContactHitbox) | deals damage | nothing |
| HitFlashComponent | visual feedback | a HealthComponent, a mesh |
| ShooterComponent | fires projectiles (only used if the stats have a weapon) | a projectile scene |

The player reuses most of those same scripts and adds `MoveInputComponent`,
`PickupCollectorComponent` and the `ThirdPersonCamera` rig. Bullets and
pickups both reuse `LifetimeComponent`. Nothing in `components/` says
"player" or "enemy". That is the test of a good component: **could you drop it
on a crate, a turret or a boss without editing it?**

Why not inheritance (`class Enemy extends Character extends Entity`)? Because
real games mix features unevenly: a breakable crate needs health but not
movement, a bullet needs a hitbox but not health. Deep inheritance forces you to
pick one family tree. Components let you mix freely.

**Swap the brain, keep the body.** Ranged enemies use
`entities/enemy/ranged_enemy.tscn`: the same `enemy.gd` and the same
components, but `KeepDistanceComponent` (stay about 9 m away and circle)
instead of `ChaseComponent`. `EnemyStats.scene` lets one enemy type pick that
scene, so the spawner didn't need to know ranged enemies exist.

**One gun component, two owners.** The Spitter shoots with the exact same
`ShooterComponent` as the player. The player calls `try_shoot()` when the
mouse button is held and aims at the crosshair; `enemy.gd` calls it when the
player is within `attack_range` and aims at the player's chest. Its bullets
use `enemy_projectile.tscn`, which is the same script with the hitbox on the
`enemy_attacks` layer. Whether an enemy shoots at all is data: give its
EnemyStats a `weapon`.

### How the game went from 2D to 3D

This project has been rebuilt twice: top-down arena → vertical phone shooter
→ third-person 3D shooter. The third change touched every file, because 2D
and 3D are different node types in Godot (`Area2D` → `Area3D`,
`Vector2` → `Vector3`). But look at what kept its *design*:

* `HealthComponent`, `StateMachine`, `State`, `EventBus`, `DifficultyDirector`,
  `ScoreKeeper`, `UpgradeDropper`, every `Upgrade` and `Weapon`: unchanged or
  one type name changed. None of them cared about space.
* Hitbox, hurtbox and pickup collector: only `extends Area2D` became `extends Area3D`.
* The vertical-shooter-only pieces (`DiveComponent`, `ScreenClampComponent`,
  `DespawnOffscreenComponent`, the starfield) were simply deleted, and two
  new small pieces (`LifetimeComponent`, `ThirdPersonCamera`) took their place.

Code that knows less survives bigger changes.

**Pure maths is split out.** The interesting decisions
(`MoveInputComponent.to_world()`, `ChaseComponent.direction_between()`,
`KeepDistanceComponent.decide()`, `ShooterComponent.spread_direction()`) take
plain vectors and return a vector. They don't need a scene, so the tests call
them directly.

## 2. The third-person camera (`components/camera/`)

`ThirdPersonCamera` is a small rig: the root turns left/right (yaw), a `Pitch`
child turns up/down, a `SpringArm3D` pulls the camera closer when a wall is
behind you, and the `Camera3D` sits at the end, a bit to the right for an
over-the-shoulder view.

Three ideas worth noticing:

* **The player body never rotates.** The rig is a child of the player, so if
  the body turned, the camera would spin with it. Instead only `Visual` turns
  to face where the camera looks (`player._face_aim()`).
* **Movement is camera-relative.** `MoveInputComponent` reads WASD and turns it
  into a world direction using the rig's facing, flattened onto the floor. So
  W always means "into the screen", wherever you look.
* **Aim at the crosshair, shoot from the gun.** The camera casts a ray from the
  centre of the screen (`get_aim_point()`), and the player fires from the
  muzzle *toward that point*. That is how almost every third-person shooter
  works, because the gun and the camera are in different places.

## 3. "Call down, signal up"

* A parent may **call methods** on its children (`player.gd` calls `shooter.try_shoot()`).
* A child **emits signals** and does not care who listens (`HealthComponent.died`).

So components never reach upward with `get_parent()`. When a component needs
another node, it gets it through an `@export` that you wire in the editor
(`HurtboxComponent.health_component`). Dependencies are visible in the
Inspector instead of hidden in code.

## 4. Event bus for far-apart systems (`autoload/event_bus.gd`)

An enemy dying should raise the score and update the HUD, but the enemy should
not know a score or HUD exists. So the enemy emits `EventBus.enemy_died`,
`ScoreKeeper` listens and emits `EventBus.score_changed`, and the HUD listens to that.

Delete the HUD and the game still runs. Add a sound system later and it just
listens to `enemy_died` too, without touching enemy code.

Use it sparingly: every signal on the bus is a global dependency. Rule of
thumb: **local signal if the nodes are in the same scene, event bus if they are not.**
`player.gd` shows the bridge: it turns its local `health_changed` into a global
`player_health_changed`.

## 5. Data-driven design with Resources (`data/`)

`EnemyStats` is a `Resource`: a bag of numbers and colors. The four enemy
types (Slime, Runner, Spitter, Brute) are four `.tres` files. The Spitter adds
a `weapon` and its own `scene`; the rest share one `enemy.tscn`. A new enemy type is a new file made in the editor, no code.
Separating **behaviour (code)** from **content (data)** is one of the most
transferable habits in software.

`Weapon` (`data/weapon.gd`, `data/weapons/`) is the same idea for guns: fire
rate, bullets per shot, fan angle, damage multiplier, bullet speed and size.
Blaster, Spread shot, Rapid fire and Heavy cannon are four `.tres` files and
zero new code. A new gun is a new file.

## 6. Upgrades and power-ups: the strategy pattern with Resources (`data/upgrade.gd`, `data/upgrades/`)

Upgrades show the next step after EnemyStats. EnemyStats is *only* data.
An upgrade is data **plus one bit of behaviour**: `Upgrade` is a base Resource
with an `apply(target)` method, and each kind of upgrade is a tiny subclass
(`DamageUpgrade`, `FireRateUpgrade`, `MoveSpeedUpgrade`, `HealUpgrade`,
`WeaponPowerUp`) that overrides it. Each one is also a `.tres` file, so its numbers and how often it
drops (`drop_weight`) are tuned in the Inspector.

Follow one pickup through the game and notice who knows what:

1. An enemy dies and emits `EventBus.enemy_died`. It knows nothing about drops.
2. `UpgradeDropper` (a system, next to ScoreKeeper) hears it, rolls
   `drop_chance`, picks a weighted random `Upgrade` and spawns a `Pickup`.
3. `Pickup` floats where the enemy died and shows the upgrade's color and icon. It doesn't know what it does.
4. The player's `PickupCollectorComponent` overlaps it and emits `collected(upgrade)`.
5. `player.gd` calls `upgrade.apply(self)` and emits `EventBus.upgrade_collected`.
6. `FireRateUpgrade.apply()` finds the ShooterComponent and raises `fire_rate_multiplier`.
   The HUD hears the event and shows "Fire rate up!".

Only step 6 is specific to one upgrade. A new upgrade (shield, faster
bullets, a magnet) is one new subclass plus one `.tres` added to
`UpgradeDropper.upgrades` in `main.tscn`. Nothing in steps 1 to 5 changes.
That is the **open/closed principle**: open for extension, closed for modification.

Upgrades find components with `Upgrade.find_component(target, ShooterComponent)`
instead of requiring a `Player`. So they work on anything that has the right
component (the tests use a plain `Node`), and do nothing on things that don't.

**Permanent vs temporary.** Weapon power-ups go through the exact same six
steps. Only step 6 differs: `WeaponPowerUp.apply()` calls
`shooter.equip_weapon(weapon, duration)`, and the ShooterComponent owns the
countdown back to its `default_weapon`. The pickup only asks
`upgrade.is_temporary()` to decide whether to draw a ring.

The tricky design question was: *if I have +2 damage and pick up the Heavy
cannon, what happens to my +2?* The answer is to keep the two kinds of numbers
apart:

* **Stats** (`base_damage`, `fire_rate_multiplier` on ShooterComponent,
  `max_speed` on VelocityComponent) only ever go up, and stat ups change them.
* **The weapon** (a `Weapon` resource) is swapped in and out by power-ups.
* The shooter **combines** them every shot: `get_damage()` is
  `base_damage × weapon.damage_multiplier`, `get_shots_per_second()` is
  `weapon.shots_per_second × fire_rate_multiplier`.

Because nothing overwrites anything, a power-up running out can simply put the
default weapon back. Your stat ups are never lost. (If power-ups had changed
`damage` directly, "undo" would have to remember the old value, and two
overlapping power-ups would undo each other wrongly. Combining at read time
avoids that whole class of bug.)

The HUD shows the weapon timer by listening to `EventBus.weapon_changed`,
which `player.gd` forwards from the shooter's local `weapon_changed` signal,
just like health.

## 7. Difficulty that grows (`systems/difficulty_director.gd`)

Enemies get harder over time, but no enemy knows that. `DifficultyDirector` is
the one place that tracks time: every `seconds_per_level` (20) it raises
`level` and emits `EventBus.difficulty_changed`. The HUD shows it.

`EnemySpawner` has an optional `difficulty` export. When it spawns, it:

1. only picks enemy types whose `min_level` has been reached (Runners and
   Spitters from level 2, Brutes from level 3 as shown in the HUD),
2. asks `difficulty.scale_stats(stats)` for a **copy** of the EnemyStats with
   more health (+30% per level), a little more speed (capped at +60%) and more score.

`EnemyStats.scaled()` uses `duplicate()`, so the `.tres` files on disk are
never changed: every spawn starts from the same tuned numbers. `enemy.gd` did
not change at all; it just receives tougher data. Remove the director from
`main.tscn` and the spawner falls back to base strength. All the tuning
numbers are `@export`s, so balance the game in the Inspector.

## 8. State machine (`components/state_machine/`, `entities/player/states/`)

The player has three states: Idle, Move, Dash (a quick burst in the direction you are steering). Each is a small script with
`enter()`, `exit()` and `physics_update()`. Dash shows why this helps: it turns
invulnerability on in `enter()` and off in `exit()`, so there is exactly one
place to look if the player ever gets stuck invulnerable.

Jumping is *not* a state. States only decide the ground (XZ) velocity, and a
jump only sets the vertical (Y) velocity, so you can jump while idle, moving
or dashing without three copies of the jump code. `VelocityComponent` enforces
the split: steering never touches Y, and gravity never touches XZ.

States only *request* a switch (`request(&"dash")`); the machine performs it.
One owner of "what state are we in" means no two scripts fight over it.

## 9. Collision layers instead of if-statements

Project Settings > Layer Names: `world`, `player`, `enemy`, `player_attacks`, `enemy_attacks`.

* Bullet hitbox is on `player_attacks`; enemy hurtboxes look at `player_attacks`.
* Enemy contact hitbox is on `enemy_attacks`; the player hurtbox looks at `enemy_attacks`.
* Spitter bullets use `enemy_projectile.tscn`, whose hitbox is on `enemy_attacks` too.
* Pickups are on `pickups`; only the player's PickupCollectorComponent looks at it,
  so enemies and bullets fly straight through them.
* The camera's aim ray looks at `world` and `enemy`, so the crosshair "sticks" to enemies and walls.
* Bullets ray-cast against `world` each frame, so cover blocks them.

So "bullets can't hurt the player" is configuration, not code. Friendly fire
would be one checkbox.

## 10. Explicit update order

`player.gd` runs `state_machine.physics_update()` (ground velocity), *then*
the jump check (vertical velocity), *then* `velocity_component.move()`, *then*
turns to face the aim, and only *then* shoots, so bullets leave from where the
gun is this frame, not last frame. Godot's default order (parents before children) is
easy to forget, so when order matters, one script calls the others in sequence.

## 11. Testable pieces (`tests/`)

Because `HealthComponent` doesn't depend on anything, it can be tested in a
few lines with no scene. If something is hard to test, that is usually a sign
it knows about too many other things.

## A word of caution

Architecture is a tool, not the goal. This project is "over-structured" on
purpose so you can see the patterns. In your own games, start simple and pull
code into a component **the second or third time you need it**, not before.

## Exercises (roughly easy to hard)

1. **New enemy, no code:** duplicate `data/enemies/runner.tres`, tweak it (try `min_level = 4`), and add it to `EnemySpawner.enemy_types` in `main.tscn`.
2. **Sniper, no code:** a ranged enemy with a fast, hard-hitting weapon and a long `attack_range`. Make a new Weapon `.tres` and a new EnemyStats `.tres` that points at it and at `ranged_enemy.tscn`.
3. **Tune the drops and difficulty, no code:** change `drop_weight` in `data/upgrades/*.tres`, `drop_chance` on UpgradeDropper, or the growth numbers on DifficultyDirector.
4. **New weapon, no code:** make a `data/weapons/shotgun.tres` (many bullets, wide fan, low rate) and a `power_shotgun.tres` WeaponPowerUp that points at it. Add it to `UpgradeDropper.upgrades`.
5. **Rebuild the arena in the editor:** open `main.tscn`, move the pillars and low walls, add more. Each block is a mesh plus a collision shape under `World/Arena`.
6. **Death sound / particles:** react to `EventBus.enemy_died` from a new node. You should not need to edit `enemy.gd`.
7. **Aim-down-sights:** hold right mouse to zoom (lower the camera FOV, shorten the spring arm, slow the mouse). Which script should own this, and does the player need to know?
8. **Smarter chasers:** enemies walk into pillars. Write a `NavigationChaseComponent` brain that uses a `NavigationAgent3D` (bake a `NavigationRegion3D` over the arena) and swap it into `enemy.tscn`. Nothing else should change.
9. **Shield power-up:** a temporary upgrade that makes the player's hurtbox ignore hits for 5 seconds. Where should the timer live: in the upgrade, the player, or a new component? (Compare with how ShooterComponent owns the weapon timer.)
10. **Write a test** for whatever you built in `tests/run_tests.gd`.
