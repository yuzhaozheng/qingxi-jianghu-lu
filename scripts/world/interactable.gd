class_name Interactable
extends Area2D
## Base class for anything the player can use with the interact key.

@export var display_name: String = "可交互物"
@export var prompt: String = "按 E 交互"
@export var dialogue_id: String = ""
@export var item_id: String = ""
@export var item_amount: int = 1
@export var one_shot: bool = false

var _used: bool = false

func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 16
	collision_mask = 0

func can_interact() -> bool:
	return not (one_shot and _used)

func interact(_actor: Node) -> void:
	if not can_interact():
		EventBus.toast_requested.emit("这里已经没有可用的东西了")
		return
	_used = true
	EventBus.interaction_requested.emit(self)
	if not item_id.is_empty():
		Inventory.add_item(item_id, item_amount)
		var item := DataRegistry.get_entry("items", item_id)
		EventBus.toast_requested.emit("获得 %s ×%d" % [item.get("name", item_id), item_amount])
	if not dialogue_id.is_empty():
		DialogueManager.start_dialogue(dialogue_id)
	elif item_id.is_empty():
		EventBus.toast_requested.emit(display_name)
