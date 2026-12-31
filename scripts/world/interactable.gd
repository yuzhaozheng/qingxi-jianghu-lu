class_name Interactable
extends Area2D
## Base class for anything the player can use with the interact key.

@export var display_name: String = "可交互物"
@export var prompt: String = "按 E 交互"
@export var dialogue_id: String = ""
@export var item_id: String = ""
@export var item_amount: int = 1
@export var one_shot: bool = false
@export var action: String = ""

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
	if action != "":
		_run_action()
		return
	if not item_id.is_empty():
		Inventory.add_item(item_id, item_amount)
		var item := DataRegistry.get_entry("items", item_id)
		EventBus.toast_requested.emit("获得 %s ×%d" % [item.get("name", item_id), item_amount])
	if not dialogue_id.is_empty():
		DialogueManager.start_dialogue(dialogue_id)
	elif item_id.is_empty():
		EventBus.toast_requested.emit(display_name)

func _run_action() -> void:
	match action:
		"sleep":
			TimeSystem.sleep_until_morning()
			GameState.change_stat("hp", 999)
			GameState.change_stat("inner_power", 999)
			GameState.change_stat("stamina", 999)
			GameState.change_stat("mood", 10)
			GameState.change_stat("satiety", -15)
			EventBus.toast_requested.emit("睡了一觉，天亮了")
			SaveManager.save_game(1)
		"fish":
			if int(GameState.stats.get("stamina", 0)) < 5:
				EventBus.toast_requested.emit("太累了，先休息一下")
				return
			GameState.change_stat("stamina", -5)
			Inventory.add_item("qingxi_fish", 1)
			EventBus.toast_requested.emit("钓到青溪鱼 ×1")
		"cook":
			if Inventory.remove_item("qingxi_fish", 1):
				Inventory.add_item("grilled_fish", 1)
				EventBus.toast_requested.emit("烤好了一条鱼（背包里查看）")
			else:
				EventBus.toast_requested.emit("灶台还热着。先去溪边钓条鱼吧")
		"campfire":
			GameState.change_stat("mood", 5)
			EventBus.toast_requested.emit("篝火暖洋洋的，心境好了些")
		"house":
			EventBus.toast_requested.emit("破屋漏雨，得找木材修缮")
		"waterwheel":
			EventBus.toast_requested.emit("水车吱呀转着，引溪水入药田")
		"bamboo":
			EventBus.toast_requested.emit("竹林深处有风声。夜里小心野狼")
		"gate":
			EventBus.toast_requested.emit("谷口外是官道。青石镇还在筹备中")
		"atang":
			EventBus.toast_requested.emit("阿棠：药田我看着呢，你先把屋子收拾好")
		_:
			EventBus.toast_requested.emit(display_name)
