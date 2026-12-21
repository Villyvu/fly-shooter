class_name Upgrade
extends Resource
## Base class for everything a pickup can do to the ship.
##
## Two families share it: permanent stat ups (damage, fire rate, move speed,
## repair) and temporary weapon power-ups (WeaponPowerUp).
##
## This is the "strategy" pattern built on Resources: every upgrade type is a
## small subclass that overrides apply(). The pickup, the collector and the
## dropper only ever talk to this base class, so adding a new upgrade (shield,
## speed, piercing bullets...) never changes them.
##
## Each concrete upgrade is also a .tres file in data/upgrades/, so its numbers
## (and how often it drops) are tuned in the Inspector, not in code.

@export var display_name: String = "Upgrade"
## One or two characters drawn on the pickup.
@export var icon_text: String = "?"
@export var color: Color = Color.WHITE
## Relative drop chance compared to the other upgrades. 2 = twice as common as 1.
@export var drop_weight: float = 1.0


## Changes `target` (the ship). Override in subclasses.
func apply(_target: Node) -> void:
	pass


## True for effects that wear off (power-ups). Pickups draw these differently.
func is_temporary() -> bool:
	return false


## Helper for subclasses: the first direct child of `target` using `script`,
## e.g. find_component(ship, ShooterComponent). Returns null if there is none,
## so an upgrade on something without that component just does nothing.
static func find_component(target: Node, script: Script) -> Node:
	for child in target.get_children():
		if is_instance_of(child, script):
			return child
	return null
