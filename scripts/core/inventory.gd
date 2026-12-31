extends Node
## Stack-based inventory. Item definitions live in data/items/items.json.

var _items: Dictionary = {}

func add_item(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	_items[item_id] = count(item_id) + amount
	EventBus.inventory_changed.emit(item_id, count(item_id))

func remove_item(item_id: String, amount: int = 1) -> bool:
	if amount <= 0 or count(item_id) < amount:
		return false
	_items[item_id] = count(item_id) - amount
	if int(_items[item_id]) <= 0:
		_items.erase(item_id)
	EventBus.inventory_changed.emit(item_id, count(item_id))
	return true

func count(item_id: String) -> int:
	return int(_items.get(item_id, 0))

func has_item(item_id: String, amount: int = 1) -> bool:
	return count(item_id) >= amount

func all_items() -> Dictionary:
	return _items.duplicate(true)

func to_save_data() -> Dictionary:
	return _items.duplicate(true)

func apply_save_data(data: Dictionary) -> void:
	_items = data.duplicate(true)
	for item_id in _items:
		EventBus.inventory_changed.emit(String(item_id), count(String(item_id)))
