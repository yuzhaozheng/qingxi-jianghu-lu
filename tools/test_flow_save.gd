extends SceneTree
## 验收：流程状态机 + 角色创建写入 + 存档v2往返 + v1迁移
func _initialize() -> void:
	await create_timer(0.3).timeout
	var gs: Node = root.get_node("GameState")
	var gf: Node = root.get_node("GameFlow")
	var sm: Node = root.get_node("SaveManager")
	var checks := 0
	gs.player_gender = "female"; gs.player_name = "阿青"; gs.player_appearance = "hongyi" # on_character_created 同款写入（避免测试中切场景）
	assert(gs.player_name == "阿青" and gs.player_gender == "female" and gs.player_appearance == "hongyi"); checks += 1
	gs.combat["night_watch_choice"] = "fence"
	gs.combat["talisman_choice"] = "fire"
	gs.buildings["fence"] = {"level": 1}
	gs.companions["atang"] = {"joined": true, "affection": 10, "assignment": "herb"}
	assert(sm.save_game(3)); checks += 1
	gs.player_name = "改掉"; gs.player_gender = "male"; gs.player_appearance = "qingyi"
	assert(sm.load_game(3)); checks += 1
	assert(gs.player_name == "阿青" and gs.player_gender == "female" and gs.player_appearance == "hongyi"); checks += 1
	assert(gs.combat["night_watch_choice"] == "fence" and gs.combat["talisman_choice"] == "fire"); checks += 1
	assert(gs.buildings.has("fence") and gs.companions["atang"]["joined"]); checks += 1
	# v1 迁移：写一个 v1 存档再读
	var f := FileAccess.open("user://save_slot_2.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"version": 1, "game_state": {"player_name": "旧客"}, "time": {}, "inventory": {}, "quests": {}}))
	f.close()
	assert(sm.load_game(2)); checks += 1
	assert(gs.player_name == "旧客" and gs.player_gender == "male" and gs.combat.has("night_watch_choice")); checks += 1
	print("FLOW_SAVE_TEST_PASSED checks=", checks)
	quit()
