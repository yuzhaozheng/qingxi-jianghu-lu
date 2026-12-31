extends Node2D
## Framework milestone entry point.
## Starts Chapter 1 quest/dialogue data and leaves region loading to a
## future SceneRouter once Qingshi Town and secret realms exist.

func _ready() -> void:
	QuestManager.start_quest("CH01_MAIN")
	EventBus.game_started.emit()
	EventBus.toast_requested.emit("WASD 移动，E 交互，Tab 背包，Esc 存档，F9 读档")
