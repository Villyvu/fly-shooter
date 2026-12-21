extends Node
## Global signal hub ("event bus"), registered as the EventBus autoload.
##
## Use it for messages between parts of the game that are far apart in the
## scene tree and should not know about each other, e.g. an enemy dying and
## the HUD updating the score. For parent/child talk, use normal signals on the
## nodes themselves instead. Keep this file small: every signal here is a
## global dependency.

## An enemy was killed. Anyone can react (score, sound, particles, stats...).
signal enemy_died(score_value: int, at_position: Vector3)

## The total score changed. Emitted by ScoreKeeper.
signal score_changed(new_score: int)

## The player's health changed. Emitted by Player.
signal player_health_changed(current: int, maximum: int)

## The player ran out of health.
signal player_died

## The player picked up an upgrade (already applied). Emitted by Player.
signal upgrade_collected(upgrade: Upgrade)

## The player's weapon changed. duration = seconds it lasts, 0 = default weapon.
signal weapon_changed(weapon: Weapon, duration: float)

## The game got harder. Emitted by DifficultyDirector.
signal difficulty_changed(level: int)
