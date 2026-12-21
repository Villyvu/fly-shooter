class_name PickupCollectorComponent
extends Area2D
## Picks up anything on the "pickups" collision layer and announces what it got.
##
## It doesn't know what an upgrade does. It only passes the Upgrade resource on;
## the owner (the player) decides what to do with it.

signal collected(upgrade: Upgrade)


func _ready() -> void:
	monitorable = false
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	var pickup := area as Pickup
	if pickup and pickup.upgrade and not pickup.is_queued_for_deletion():
		var upgrade := pickup.upgrade
		pickup.queue_free()
		collected.emit(upgrade)
