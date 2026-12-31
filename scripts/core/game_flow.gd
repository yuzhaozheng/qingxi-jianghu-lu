extends Node
## 统一流程控制器：所有场景跳转只走这里。
## 流程：主菜单 -> 序章 -> 第一章标题/角色创建 -> 青溪谷（破屋）
##       主菜单 -> 回顾序章 -> 主菜单；主菜单 -> 读档 -> 青溪谷

enum Stage { MAIN_MENU, PROLOGUE, CHAPTER_TITLE, CHARACTER_CREATION, IN_GAME }

const SCENES := {
	Stage.MAIN_MENU: "res://scenes/ui/main_menu.tscn",
	Stage.PROLOGUE: "res://scenes/ui/prologue.tscn",
	Stage.CHAPTER_TITLE: "res://scenes/ui/character_creation.tscn",
	Stage.CHARACTER_CREATION: "res://scenes/ui/character_creation.tscn",
	Stage.IN_GAME: "res://scenes/main.tscn",
}

var stage: Stage = Stage.MAIN_MENU
var _prologue_replay := false

func go_to(next: Stage) -> void:
	stage = next
	get_tree().change_scene_to_file(SCENES[next])

func start_new_game() -> void:
	_prologue_replay = false
	go_to(Stage.PROLOGUE)

func replay_prologue() -> void:
	_prologue_replay = true
	go_to(Stage.PROLOGUE)

func on_prologue_finished() -> void:
	GameState.world_state["seen_prologue"] = true
	if _prologue_replay:
		_prologue_replay = false
		go_to(Stage.MAIN_MENU)
	else:
		go_to(Stage.CHAPTER_TITLE)

func on_character_created(gender: String, player_name: String, appearance: String = "qingyi") -> void:
	GameState.player_gender = gender
	GameState.player_appearance = appearance
	GameState.player_name = player_name
	GameState.world_state["spawn_at_broken_house"] = true
	go_to(Stage.IN_GAME)

func continue_game(slot: int = 1) -> void:
	GameState.world_state["pending_load_slot"] = slot
	go_to(Stage.IN_GAME)

func back_to_menu() -> void:
	go_to(Stage.MAIN_MENU)
