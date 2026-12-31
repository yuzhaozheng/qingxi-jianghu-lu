extends Node2D
## Entry point: quest start, day/night tint, satiety drain.

var _modulate: CanvasModulate
var _last_hour: int = -1

func _ready() -> void:
	_modulate = CanvasModulate.new()
	add_child(_modulate)
	QuestManager.start_quest("CH01_MAIN")
	EventBus.game_started.emit()
	EventBus.time_changed.connect(_on_time_changed)
	_on_time_changed(TimeSystem.day, TimeSystem.hour, TimeSystem.minute, TimeSystem.season_name())
	EventBus.toast_requested.emit("WASD 移动，E 交互，F 吃饭，Tab 背包，Esc 存档，F9 读档")
	if bool(GameState.world_state.get("spawn_at_broken_house", false)):
		GameState.world_state.erase("spawn_at_broken_house")
		var player := get_tree().get_first_node_in_group("player") as Node2D
		if player != null:
			player.global_position = Vector2(-480, 84)
		EventBus.toast_requested.emit("你在破屋前睁开了眼。怀里有一块半块青玉。")
	var pending := int(GameState.world_state.get("pending_load_slot", 0))
	if pending > 0:
		GameState.world_state.erase("pending_load_slot")
		SaveManager.load_game(pending)

func _on_time_changed(_day: int, hour: int, minute: int, _season: String) -> void:
	var t := hour + minute / 60.0
	var tint: Color
	if t < 5.5 or t >= 20.0:
		tint = Color(0.45, 0.5, 0.75)
	elif t < 7.5:
		tint = Color(0.45, 0.5, 0.75).lerp(Color(1.05, 0.95, 0.85), (t - 5.5) / 2.0)
	elif t < 17.0:
		tint = Color(1, 1, 1)
	elif t < 19.5:
		tint = Color(1, 1, 1).lerp(Color(1.05, 0.8, 0.65), (t - 17.0) / 2.5)
	else:
		tint = Color(1.05, 0.8, 0.65).lerp(Color(0.45, 0.5, 0.75), (t - 19.5) / 0.5)
	_modulate.color = tint
	if hour != _last_hour:
		if _last_hour != -1:
			GameState.change_stat("satiety", -2)
			if int(GameState.stats.get("satiety", 0)) <= 0:
				EventBus.toast_requested.emit("肚子饿了，按 F 吃饭或去灶台做饭")
		_last_hour = hour
