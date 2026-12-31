extends SceneTree
## Stage 1 acceptance test (headless):
## godot --headless --path . --script res://tools/test_stage1.gd

var failures: Array[String] = []
var Inventory: Node
var TimeSystem: Node
var SaveManager: Node
var QuestManager: Node

func check(cond: bool, name: String) -> void:
	if cond:
		print("PASS: ", name)
	else:
		failures.append(name)
		print("FAIL: ", name)

func _initialize() -> void:
	Inventory = root.get_node("Inventory")
	TimeSystem = root.get_node("TimeSystem")
	SaveManager = root.get_node("SaveManager")
	QuestManager = root.get_node("QuestManager")
	var scene: PackedScene = load("res://scenes/main.tscn")
	var instance := scene.instantiate()
	root.add_child(instance)
	await process_frame
	await process_frame
	await physics_frame

	var player := get_first_node_in_group("player") as CharacterBody2D
	check(player != null, "player exists")
	var interactables := get_nodes_in_group("interactable")
	check(interactables.size() >= 10, "interactables >= 10 (got %d)" % interactables.size())

	# Walk simulation: velocity + move_and_slide toward gate, check progress & bounds
	player.global_position = Vector2(-480, 84)
	for i in range(120):
		player.velocity = Vector2(180, 0)
		player.move_and_slide()
		await physics_frame
	check(player.global_position.x > -200, "player moves east (x=%.0f)" % player.global_position.x)

	# Stream blocks except bridge: push east at y=-200, should stop before x=240
	player.global_position = Vector2(180, -200)
	for i in range(90):
		player.velocity = Vector2(180, 0)
		player.move_and_slide()
		await physics_frame
	check(player.global_position.x < 240, "stream blocks off-bridge (x=%.0f)" % player.global_position.x)

	# Bridge crossing at y=84
	player.global_position = Vector2(180, 84)
	for i in range(150):
		player.velocity = Vector2(180, 0)
		player.move_and_slide()
		await physics_frame
	check(player.global_position.x > 340, "bridge crossing works (x=%.0f)" % player.global_position.x)

	# Map boundary: push south past gate gap, should stay inside
	player.global_position = Vector2(0, 500)
	for i in range(90):
		player.velocity = Vector2(0, 180)
		player.move_and_slide()
		await physics_frame
	check(player.global_position.y <= 545, "map boundary holds (y=%.0f)" % player.global_position.y)

	# Interact: wood pile gives wood; fish then cook
	var by_name := {}
	for node in interactables:
		by_name[node.display_name] = node
	by_name["木材堆"].interact(player)
	check(Inventory.count("wood") == 3, "wood pile gives wood")
	by_name["溪流钓鱼点"].interact(player)
	check(Inventory.count("qingxi_fish") == 1, "fishing gives fish")
	by_name["灶台"].interact(player)
	check(Inventory.count("grilled_fish") == 1, "cooking gives grilled fish")

	# Sleep advances day and saves
	var day_before: int = TimeSystem.day
	root.get_node("GameState").set_flag("bed_repaired")
	by_name["床铺（睡觉）"].interact(player)
	check(TimeSystem.day == day_before + 1, "sleep advances day")
	check(SaveManager.has_save(1), "sleep auto-saves")

	# Save/load roundtrip: position, inventory, quest
	player.global_position = Vector2(123, 234)
	SaveManager.save_game(1)
	player.global_position = Vector2(-700, -400)
	Inventory.remove_item("wood", 3)
	check(SaveManager.load_game(1), "load succeeds")
	check(player.global_position.distance_to(Vector2(123, 234)) < 1.0, "position restored")
	check(Inventory.count("wood") == 3, "inventory restored")
	check(QuestManager.active_quest_title() != "", "quest present after load")

	if failures.is_empty():
		print("ALL STAGE1 TESTS PASSED")
		quit(0)
	else:
		print("FAILURES: ", failures)
		quit(1)
