extends Node
## Local JSON saves. Save files contain durable state only.

const SAVE_VERSION := 2
const SAVE_PATH_TEMPLATE := "user://save_slot_%d.json"

func save_game(slot: int = 1) -> bool:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null:
		GameState.world_state["player_position"] = [player.global_position.x, player.global_position.y]
	var data := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_datetime_string_from_system(),
		"game_state": GameState.to_save_data(),
		"time": TimeSystem.to_save_data(),
		"inventory": Inventory.to_save_data(),
		"quests": QuestManager.to_save_data(),
	}
	var file := FileAccess.open(SAVE_PATH_TEMPLATE % slot, FileAccess.WRITE)
	if file == null:
		push_error("Cannot write save slot %d" % slot)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	EventBus.save_completed.emit(slot)
	EventBus.toast_requested.emit("已保存到存档位 %d" % slot)
	return true

func load_game(slot: int = 1) -> bool:
	var path := SAVE_PATH_TEMPLATE % slot
	if not FileAccess.file_exists(path):
		EventBus.toast_requested.emit("存档位 %d 为空" % slot)
		return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Invalid save file: %s" % path)
		return false
	var data: Dictionary = parsed
	if int(data.get("version", 1)) < 2:
		# v1 -> v2：补建筑/伙伴/战斗默认段（apply 时以默认值兜底）
		var gs: Dictionary = data.get("game_state", {})
		if not gs.has("player_gender"): gs["player_gender"] = "male"
		if not gs.has("buildings"): gs["buildings"] = {}
		if not gs.has("companions"): gs["companions"] = {"atang": {"joined": false, "affection": 0, "assignment": ""}}
		if not gs.has("combat"): gs["combat"] = {"defeated_bosses": [], "unlocked_skills": ["combo_1"], "realm_tier": 1, "night_watch_choice": "", "talisman_choice": ""}
		data["game_state"] = gs
	GameState.apply_save_data(data.get("game_state", {}))
	TimeSystem.apply_save_data(data.get("time", {}))
	Inventory.apply_save_data(data.get("inventory", {}))
	QuestManager.apply_save_data(data.get("quests", {}))
	var pos: Array = GameState.world_state.get("player_position", [])
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player != null and pos.size() == 2:
		player.global_position = Vector2(float(pos[0]), float(pos[1]))
	EventBus.load_completed.emit(slot)
	EventBus.toast_requested.emit("已读取存档位 %d" % slot)
	return true

func has_save(slot: int = 1) -> bool:
	return FileAccess.file_exists(SAVE_PATH_TEMPLATE % slot)
