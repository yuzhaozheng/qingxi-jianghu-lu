extends SceneTree
## Stage 2 acceptance: gather -> cook -> eat -> repair -> sleep settlement.

var failures: Array[String] = []
var Inventory: Node
var TimeSystem: Node
var SaveManager: Node
var GameState: Node

func check(cond: bool, name: String) -> void:
	print(("PASS: " if cond else "FAIL: ") + name)
	if not cond:
		failures.append(name)

func _initialize() -> void:
	for n in ["Inventory", "TimeSystem", "SaveManager", "GameState"]:
		set(n, root.get_node(n))
	var scene: PackedScene = load("res://scenes/main.tscn")
	root.add_child(scene.instantiate())
	await process_frame
	await process_frame
	await physics_frame
	var player := get_first_node_in_group("player")
	var by_name := {}
	for node in get_nodes_in_group("interactable"):
		by_name[node.display_name] = node
	check(by_name.size() >= 17, "interactables >= 17 (got %d)" % by_name.size())

	var stamina0: int = GameState.stats["stamina"]
	by_name["溪边取水"].interact(player)
	by_name["野菜丛"].interact(player)
	by_name["溪流钓鱼点"].interact(player)
	check(Inventory.count("clear_water") == 2, "water gathered")
	check(Inventory.count("wild_vegetable") == 2, "vegetables gathered")
	check(GameState.stats["stamina"] < stamina0, "stamina spent gathering")

	by_name["灶台"].interact(player)
	check(Inventory.count("grilled_fish") == 1, "grilled fish cooked")
	var satiety0: int = GameState.stats["satiety"]
	player._eat()
	check(GameState.stats["satiety"] > satiety0, "eating restores satiety")

	by_name["灶台"].interact(player)
	check(Inventory.count("vegetable_soup") == 1, "vegetable soup cooked")

	# Gather repair materials (repeatable nodes)
	for i in range(3):
		by_name["木材堆"].interact(player)
	by_name["砍竹子"].interact(player)
	by_name["砍竹子"].interact(player)
	by_name["石料堆"].interact(player)
	check(Inventory.count("wood") >= 7, "wood for repairs (%d)" % Inventory.count("wood"))
	check(Inventory.count("bamboo") >= 5, "bamboo for repairs (%d)" % Inventory.count("bamboo"))
	check(Inventory.count("stone") >= 2, "stone gathered")

	by_name["破屋"].interact(player)
	check(GameState.has_flag("roof_repaired"), "roof repaired")
	by_name["床铺（睡觉）"].interact(player)
	check(GameState.has_flag("bed_repaired"), "bed repaired")

	var day0: int = TimeSystem.day
	GameState.change_stat("stamina", -50)
	by_name["床铺（睡觉）"].interact(player)
	check(TimeSystem.day == day0 + 1, "sleep settlement advances day")
	check(GameState.stats["stamina"] == GameState.stats["max_stamina"], "stamina restored after sleep")
	check(SaveManager.has_save(1), "sleep auto-saved")

	# Repair flags survive save/load
	GameState.flags.erase("roof_repaired")
	SaveManager.load_game(1)
	check(GameState.has_flag("roof_repaired"), "repair flag restored from save")

	if failures.is_empty():
		print("ALL STAGE2 TESTS PASSED")
		quit(0)
	else:
		print("FAILURES: ", failures)
		quit(1)
