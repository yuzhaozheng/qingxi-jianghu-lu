extends CanvasLayer
## Minimal HUD for the framework milestone: time, quest, stats, toast, dialogue.

@onready var time_label: Label = $Root/TopBar/TimeLabel
@onready var quest_label: Label = $Root/TopBar/QuestLabel
@onready var stats_label: Label = $Root/StatsLabel
@onready var toast_label: Label = $Root/ToastLabel
@onready var dialogue_panel: PanelContainer = $Root/DialoguePanel
@onready var dialogue_label: Label = $Root/DialoguePanel/Margin/DialogueLabel

var _toast_timer: float = 0.0

func _ready() -> void:
	dialogue_panel.visible = false
	EventBus.time_changed.connect(_on_time_changed)
	EventBus.player_stats_changed.connect(_on_stats_changed)
	EventBus.quest_started.connect(_on_quest_changed)
	EventBus.quest_step_changed.connect(_on_quest_step_changed)
	EventBus.quest_completed.connect(_on_quest_changed)
	EventBus.toast_requested.connect(_show_toast)
	EventBus.dialogue_line_changed.connect(_on_dialogue_line)
	EventBus.dialogue_finished.connect(_on_dialogue_finished)
	_refresh_all()

func _process(delta: float) -> void:
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			toast_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		SaveManager.save_game(1)
	elif DialogueManager.is_active() and event.is_action_pressed("interact"):
		DialogueManager.next_line()

func _refresh_all() -> void:
	time_label.text = TimeSystem.time_text()
	quest_label.text = QuestManager.active_quest_title()
	_on_stats_changed(GameState.stats)

func _on_time_changed(_day: int, _hour: int, _minute: int, _season: String) -> void:
	time_label.text = TimeSystem.time_text()

func _on_stats_changed(stats: Dictionary) -> void:
	stats_label.text = "气血 %d/%d  内力 %d/%d  饱食 %d  心境 %d" % [
		int(stats.get("hp", 0)), int(stats.get("max_hp", 100)),
		int(stats.get("inner_power", 0)), int(stats.get("max_inner_power", 50)),
		int(stats.get("satiety", 0)), int(stats.get("mood", 0)),
	]

func _on_quest_changed(_quest_id: String) -> void:
	quest_label.text = QuestManager.active_quest_title()

func _on_quest_step_changed(_quest_id: String, _step_index: int) -> void:
	quest_label.text = QuestManager.active_quest_title()

func _show_toast(message: String) -> void:
	toast_label.text = message
	_toast_timer = 2.5

func _on_dialogue_line(speaker: String, text: String, _choices: Array) -> void:
	dialogue_panel.visible = true
	dialogue_label.text = "%s：%s\n（按 E 继续）" % [speaker, text]

func _on_dialogue_finished(_dialogue_id: String) -> void:
	dialogue_panel.visible = false
