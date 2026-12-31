extends Node
## Runtime world state that belongs in a save file.
## Temporary演出 state (camera moves, tweens, one-off effects) does not belong here.

var player_name: String = "无名客"
var player_gender: String = "male"
var player_appearance: String = "qingyi" # qingyi/suyi/hongyi 配色
var manor_name: String = "青溪山庄"
var stats: Dictionary = {
	"hp": 100,
	"max_hp": 100,
	"inner_power": 50,
	"max_inner_power": 50,
	"stamina": 100,
	"max_stamina": 100,
	"satiety": 80,
	"max_satiety": 100,
	"mood": 70,
	"max_mood": 100,
}
var variables: Dictionary = {}
var flags: Dictionary = {}
var unlocks: Dictionary = {
	"alchemy": false,
	"commission_board": false,
	"qingshi_town": false,
}
var relationships: Dictionary = {}
## 存档 v2 预留：建筑 / 伙伴 / 战斗状态
var buildings: Dictionary = {}
var companions: Dictionary = {"atang": {"joined": false, "affection": 0, "assignment": ""}}
var combat: Dictionary = {"defeated_bosses": [], "unlocked_skills": ["combo_1"], "realm_tier": 1, "night_watch_choice": "", "talisman_choice": ""}
var world_state: Dictionary = {
	"current_region": "qingxi_valley",
	"manor_reputation": 0,
}

func set_variable(key: String, value: Variant) -> void:
	variables[key] = value

func get_variable(key: String, default_value: Variant = null) -> Variant:
	return variables.get(key, default_value)

func set_flag(key: String, value: bool = true) -> void:
	flags[key] = value

func has_flag(key: String) -> bool:
	return bool(flags.get(key, false))

func unlock(key: String) -> void:
	unlocks[key] = true

func is_unlocked(key: String) -> bool:
	return bool(unlocks.get(key, false))

func change_stat(stat_name: String, amount: int) -> void:
	if not stats.has(stat_name):
		return
	var max_key := "max_" + stat_name
	var max_value := int(stats.get(max_key, 100))
	stats[stat_name] = clampi(int(stats[stat_name]) + amount, 0, max_value)
	EventBus.player_stats_changed.emit(stats.duplicate())

func to_save_data() -> Dictionary:
	return {
		"player_name": player_name,
		"manor_name": manor_name,
		"stats": stats.duplicate(true),
		"variables": variables.duplicate(true),
		"flags": flags.duplicate(true),
		"unlocks": unlocks.duplicate(true),
		"relationships": relationships.duplicate(true),
		"world_state": world_state.duplicate(true),
		"player_gender": player_gender,
		"player_appearance": player_appearance,
		"buildings": buildings.duplicate(true),
		"companions": companions.duplicate(true),
		"combat": combat.duplicate(true),
	}

func apply_save_data(data: Dictionary) -> void:
	player_name = String(data.get("player_name", player_name))
	manor_name = String(data.get("manor_name", manor_name))
	stats = data.get("stats", stats).duplicate(true)
	variables = data.get("variables", {}).duplicate(true)
	flags = data.get("flags", {}).duplicate(true)
	unlocks = data.get("unlocks", unlocks).duplicate(true)
	relationships = data.get("relationships", {}).duplicate(true)
	world_state = data.get("world_state", world_state).duplicate(true)
	player_gender = String(data.get("player_gender", "male"))
	player_appearance = String(data.get("player_appearance", "qingyi"))
	buildings = data.get("buildings", {}).duplicate(true)
	companions = data.get("companions", companions).duplicate(true)
	combat = data.get("combat", combat).duplicate(true)
	EventBus.player_stats_changed.emit(stats.duplicate())
