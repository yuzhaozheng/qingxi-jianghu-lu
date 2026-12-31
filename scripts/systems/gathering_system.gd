class_name GatheringSystem
extends RefCounted
## Gathering nodes call this after their own cooldown/availability checks.

static func gather(item_id: String, amount: int = 1) -> void:
	Inventory.add_item(item_id, amount)
	GameState.change_stat("stamina", -2)
