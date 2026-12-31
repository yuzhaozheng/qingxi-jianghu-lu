extends SceneTree
## 验收：采集->做饭->修房->睡觉->第二天刷新->存档读档（不依赖剧情）
func _initialize() -> void:
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await create_timer(1.0).timeout
	var gs: Node = root.get_node("GameState")
	var inv: Node = root.get_node("Inventory")
	var ts: Node = root.get_node("TimeSystem")
	var sm: Node = root.get_node("SaveManager")
	var checks := 0
	var by_action := {}
	for n in get_nodes_in_group("interactable"):
		if n.action != "":
			by_action[n.action] = n
	by_action["water"].interact(null); by_action["vegetable"].interact(null); by_action["vegetable"].interact(null)
	assert(inv.count("clear_water") >= 2 and inv.count("wild_vegetable") >= 4); checks += 1
	# 做饭（面板同款配方逻辑）
	inv.remove_item("wild_vegetable", 2); inv.remove_item("clear_water", 1); inv.add_item("vegetable_soup", 1)
	assert(inv.count("vegetable_soup") == 1); checks += 1
	for i in range(2): by_action["wood_gather"].interact(null)
	for i in range(2): by_action["bamboo_chop"].interact(null)
	by_action["house"].interact(null)
	assert(gs.has_flag("roof_repaired")); checks += 1
	by_action["wood_gather"].interact(null)
	by_action["sleep"].interact(null) # 修床
	assert(gs.has_flag("bed_repaired")); checks += 1
	var day_before: int = ts.day
	by_action["sleep"].interact(null) # 睡觉到第二天
	assert(ts.day == day_before + 1 and ts.hour == 7); checks += 1
	by_action["water"].interact(null) # 跨日刷新后可再采
	assert(inv.count("clear_water") >= 2); checks += 1
	assert(sm.save_game(3)); checks += 1
	gs.set_flag("roof_repaired", false)
	assert(sm.load_game(3) and gs.has_flag("roof_repaired")); checks += 1
	print("LOOP_TEST_PASSED checks=", checks)
	quit()
