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

func _spend_stamina(cost: int) -> bool:
	if int(GameState.stats.get("stamina", 0)) < cost:
		EventBus.toast_requested.emit("体力不够了，吃点东西或睡觉休息")
		return false
	GameState.change_stat("stamina", -cost)
	return true

const DAILY_LIMITS := {"water": 6, "vegetable": 4, "bamboo_chop": 3, "wood_gather": 4, "stone_gather": 4, "fish": 4}

func _gather(cost: int, item_id: String, amount: int, verb: String) -> void:
	# 每日刷新：普通采集点按天限次，跨日自动恢复；任务点(one_shot)不走此规则
	var limit := int(DAILY_LIMITS.get(action, 99))
	var key := "gather_%s_day%d" % [action, TimeSystem.day]
	var used := int(GameState.variables.get(key, 0))
	if used >= limit:
		EventBus.toast_requested.emit("这里今天采得差不多了，明天再来（采集点每日刷新）")
		return
	if not _spend_stamina(cost):
		return
	GameState.variables[key] = used + 1
	Inventory.add_item(item_id, amount)
	var item := DataRegistry.get_entry("items", item_id)
	EventBus.toast_requested.emit("%s，获得 %s ×%d" % [verb, item.get("name", item_id), amount])

func _run_action() -> void:
	match action:
		"sleep":
			if not GameState.has_flag("bed_repaired"):
				if Inventory.count("wood") >= 2 and Inventory.count("bamboo") >= 2:
					Inventory.remove_item("wood", 2)
					Inventory.remove_item("bamboo", 2)
					GameState.set_flag("bed_repaired")
					_refresh_repair_visuals()
					EventBus.toast_requested.emit("床铺修好了！再交互就能睡觉")
					QuestManager.advance_quest("CH01_MAIN")
				else:
					EventBus.toast_requested.emit("床铺破了：修缮需要木材×2 + 竹子×2（先去收集）")
				return
			_sleep_settlement()
		"water":
			_gather(2, "clear_water", 2, "在溪边取水")
		"vegetable":
			_gather(4, "wild_vegetable", 2, "采了一把野菜")
		"bamboo_chop":
			_gather(8, "bamboo", 3, "砍下几根竹子")
		"wood_gather":
			_gather(5, "wood", 3, "捡了些木材")
		"stone_gather":
			_gather(4, "stone", 2, "捡了几块石料")
		"fish":
			_gather(5, "qingxi_fish", 1, "钓到一条鱼")
		"cook":
			EventBus.toast_requested.emit("打开烹饪：选择配方制作")
			get_tree().call_group("hud", "open_cooking")
			if false:
				pass
			elif Inventory.count("qingxi_fish") >= 1:
				if not _spend_stamina(3):
					return
				Inventory.remove_item("qingxi_fish", 1)
				Inventory.add_item("grilled_fish", 1)
				EventBus.toast_requested.emit("烤好了一条鱼（按 F 吃）")
			elif Inventory.count("wild_vegetable") >= 2 and Inventory.count("clear_water") >= 1:
				if not _spend_stamina(3):
					return
				Inventory.remove_item("wild_vegetable", 2)
				Inventory.remove_item("clear_water", 1)
				Inventory.add_item("vegetable_soup", 1)
				EventBus.toast_requested.emit("煮好了一碗野菜汤（按 F 吃）")
			else:
				EventBus.toast_requested.emit("灶台还热着。烤鱼要鱼，野菜汤要野菜×2+清水×1")
		"campfire":
			GameState.change_stat("mood", 5)
			EventBus.toast_requested.emit("篝火暖洋洋的，心境好了些")
		"house":
			if GameState.has_flag("roof_repaired"):
				EventBus.toast_requested.emit("屋顶修好了，不漏雨了")
			elif Inventory.count("wood") >= 5 and Inventory.count("bamboo") >= 3:
				Inventory.remove_item("wood", 5)
				Inventory.remove_item("bamboo", 3)
				GameState.set_flag("roof_repaired")
				_refresh_repair_visuals()
				EventBus.toast_requested.emit("屋顶修缮完成！新瓦面亮起来了")
				QuestManager.advance_quest("CH01_MAIN")
			else:
				EventBus.toast_requested.emit("修屋顶需要木材×5 + 竹子×3（现有木材×%d 竹子×%d）" % [Inventory.count("wood"), Inventory.count("bamboo")])
		"waterwheel":
			EventBus.toast_requested.emit("水车吱呀转着，引溪水入药田")
		"bamboo":
			EventBus.toast_requested.emit("竹林深处有风声。夜里小心野狼")
		"gate":
			EventBus.toast_requested.emit("谷口外是官道。青石镇还在筹备中")
		"atang":
			EventBus.toast_requested.emit("阿棠：饿了就去灶台做饭，累了就回床上睡")
		_:
			EventBus.toast_requested.emit(display_name)

func _refresh_repair_visuals() -> void:
	var patch := get_tree().get_first_node_in_group("roof_patch") as Polygon2D
	if patch != null:
		patch.color = Color(0, 0, 0, 0)
	var roof := get_tree().get_first_node_in_group("roof_visual") as Polygon2D
	if roof != null:
		roof.color = Color(0.45, 0.32, 0.22, 0.95) if GameState.has_flag("roof_repaired") else Color(0.3, 0.22, 0.16, 0.55)
	var blanket := get_tree().get_first_node_in_group("bed_blanket") as Polygon2D
	if blanket != null:
		blanket.color = Color("#c94f3d") if GameState.has_flag("bed_repaired") else Color("#b5654d")

func _sleep_settlement() -> void:
	var day_before: int = TimeSystem.day
	var roof := GameState.has_flag("roof_repaired")
	TimeSystem.sleep_until_morning()
	GameState.change_stat("hp", 999 if roof else 40)
	GameState.change_stat("inner_power", 999)
	GameState.change_stat("stamina", 999)
	GameState.change_stat("mood", 10 if roof else 2)
	GameState.change_stat("satiety", -15)
	SaveManager.save_game(1)
	var lines := "第%d天结算：睡到第%d天清晨。%s 饱食 %d，记得吃早饭。" % [
		day_before, TimeSystem.day,
		"屋顶不漏雨，睡得踏实。" if roof else "屋顶还漏风，先修屋顶睡得更好。",
		int(GameState.stats.get("satiety", 0)),
	]
	EventBus.toast_requested.emit(lines)
