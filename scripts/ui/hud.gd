extends CanvasLayer
## Minimal HUD for the framework milestone: time, quest, stats, toast, dialogue.

@onready var time_label: Label = $Root/TopBar/TimeLabel
@onready var quest_label: Label = $Root/TopBar/QuestLabel
@onready var stats_label: Label = $Root/StatsLabel
@onready var toast_label: Label = $Root/ToastLabel
@onready var dialogue_panel: PanelContainer = $Root/DialoguePanel
@onready var dialogue_label: Label = $Root/DialoguePanel/Margin/DialogueLabel
@onready var prompt_label: Label = $Root/PromptLabel
@onready var inventory_panel: PanelContainer = $Root/InventoryPanel
@onready var inventory_label: Label = $Root/InventoryPanel/Margin/InventoryLabel

var _toast_timer: float = 0.0

var _cook_panel: PanelContainer
var _hotbar_label: Label
const HOTBAR := ["grilled_fish", "vegetable_soup", "bamboo_shoot_soup", "spirit_pill"]

func _ready() -> void:
	add_to_group("hud")
	_build_cooking_panel()
	_build_hotbar()
	dialogue_panel.visible = false
	inventory_panel.visible = false
	prompt_label.text = ""
	EventBus.time_changed.connect(_on_time_changed)
	EventBus.player_stats_changed.connect(_on_stats_changed)
	EventBus.quest_started.connect(_on_quest_changed)
	EventBus.quest_step_changed.connect(_on_quest_step_changed)
	EventBus.quest_completed.connect(_on_quest_changed)
	EventBus.toast_requested.connect(_show_toast)
	EventBus.dialogue_line_changed.connect(_on_dialogue_line)
	EventBus.dialogue_finished.connect(_on_dialogue_finished)
	EventBus.interact_prompt_changed.connect(_on_prompt_changed)
	EventBus.inventory_changed.connect(func(_id: String, _n: int) -> void: _refresh_inventory())
	_refresh_all()

func _process(delta: float) -> void:
	_time += delta
	if prompt_label.text != "":
		prompt_label.position.y = sin(_time * 5.0) * 3.0
	if _toast_timer > 0.0:
		_toast_timer -= delta
		if _toast_timer <= 0.45:
			toast_label.modulate.a = clampf(_toast_timer / 0.45, 0.0, 1.0)
		if _toast_timer <= 0.0:
			toast_label.text = ""
	if _dialogue_full != "" and _dialogue_shown < _dialogue_full.length():
		_dialogue_shown += delta * 28.0
		dialogue_label.text = _dialogue_full.substr(0, int(_dialogue_shown)) + "\n（按 E 继续）"

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		SaveManager.save_game(1)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F9:
		SaveManager.load_game(1)
	elif event is InputEventKey and event.pressed and event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4]:
		_use_hotbar(event.keycode - KEY_1)
	elif event.is_action_pressed("inventory"):
		inventory_panel.visible = not inventory_panel.visible
		if inventory_panel.visible:
			inventory_panel.scale = Vector2(0.92, 0.92)
			inventory_panel.modulate.a = 0.0
			var pop := create_tween().set_parallel(true)
			pop.tween_property(inventory_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			pop.tween_property(inventory_panel, "modulate:a", 1.0, 0.15)
		_refresh_inventory()
	elif DialogueManager.is_active() and event.is_action_pressed("interact"):
		DialogueManager.next_line()

func _refresh_all() -> void:
	time_label.text = TimeSystem.time_text()
	quest_label.text = QuestManager.active_quest_title()
	_on_stats_changed(GameState.stats)

func _on_time_changed(_day: int, _hour: int, _minute: int, _season: String) -> void:
	time_label.text = TimeSystem.time_text()

func _on_stats_changed(stats: Dictionary) -> void:
	stats_label.modulate = Color(1.25, 1.15, 0.85)
	var flash := create_tween()
	flash.tween_property(stats_label, "modulate", Color.WHITE, 0.45)
	stats_label.text = "气血 %d/%d  内力 %d/%d  体力 %d/%d  饱食 %d  心境 %d" % [
		int(stats.get("hp", 0)), int(stats.get("max_hp", 100)),
		int(stats.get("inner_power", 0)), int(stats.get("max_inner_power", 50)),
		int(stats.get("stamina", 0)), int(stats.get("max_stamina", 100)),
		int(stats.get("satiety", 0)), int(stats.get("mood", 0)),
	]

func _on_quest_changed(_quest_id: String) -> void:
	quest_label.text = QuestManager.active_quest_title()

func _on_quest_step_changed(_quest_id: String, _step_index: int) -> void:
	quest_label.text = QuestManager.active_quest_title()

var _prompt_base_y := 0.0
var _time := 0.0

func _on_prompt_changed(text: String) -> void:
	if text != "" and prompt_label.text == "":
		prompt_label.scale = Vector2(0.7, 0.7)
		var tween := create_tween()
		tween.tween_property(prompt_label, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	prompt_label.text = text

func _show_toast(message: String) -> void:
	toast_label.text = message
	_toast_timer = 2.5
	toast_label.modulate.a = 0.0
	toast_label.position.y = 14.0
	var tween := create_tween().set_parallel(true)
	tween.tween_property(toast_label, "modulate:a", 1.0, 0.25)
	tween.tween_property(toast_label, "position:y", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

var _dialogue_full := ""
var _dialogue_shown := 0.0

func _on_dialogue_line(speaker: String, text: String, _choices: Array) -> void:
	dialogue_panel.visible = true
	_dialogue_full = "%s：%s" % [speaker, text]
	_dialogue_shown = 0.0
	dialogue_panel.scale = Vector2(0.96, 0.96)
	var tween := create_tween()
	tween.tween_property(dialogue_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _on_dialogue_finished(_dialogue_id: String) -> void:
	dialogue_panel.visible = false
	_dialogue_full = ""

func _refresh_inventory() -> void:
	var items := Inventory.all_items()
	if items.is_empty():
		inventory_label.text = "背包\n（空）"
		return
	var cats := {"food": "食物", "medicine": "药品", "ingredient": "食材", "material": "材料", "herb": "草药", "quest": "任务物品（不可丢弃）"}
	var lines: Array[String] = ["背包"]
	for cat in cats:
		var cat_lines: Array[String] = []
		for item_id in items:
			var entry := DataRegistry.get_entry("items", String(item_id))
			if entry.get("category", "") == cat:
				cat_lines.append("  %s ×%d" % [entry.get("name", item_id), int(items[item_id])])
		if not cat_lines.is_empty():
			lines.append("【%s】" % cats[cat])
			lines.append_array(cat_lines)
	inventory_label.text = "\n".join(lines)
	_refresh_hotbar()

func _build_hotbar() -> void:
	_hotbar_label = Label.new()
	_hotbar_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hotbar_label.position = Vector2(-320, -64)
	_hotbar_label.size = Vector2(640, 30)
	_hotbar_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hotbar_label.add_theme_font_size_override("font_size", 19)
	_hotbar_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	_hotbar_label.add_theme_constant_override("shadow_offset_x", 2)
	_hotbar_label.add_theme_constant_override("shadow_offset_y", 2)
	$Root.add_child(_hotbar_label)
	_refresh_hotbar()

func _refresh_hotbar() -> void:
	if _hotbar_label == null:
		return
	var parts: Array[String] = []
	for i in range(HOTBAR.size()):
		var entry := DataRegistry.get_entry("items", HOTBAR[i])
		parts.append("[%d] %s×%d" % [i + 1, entry.get("name", HOTBAR[i]), Inventory.count(HOTBAR[i])])
	_hotbar_label.text = "  ".join(parts)

func _use_hotbar(index: int) -> void:
	var item_id: String = HOTBAR[index]
	if Inventory.count(item_id) <= 0:
		EventBus.toast_requested.emit("快捷栏 %d 没有物品" % (index + 1))
		return
	var entry := DataRegistry.get_entry("items", item_id)
	if entry.get("category", "") == "quest":
		EventBus.toast_requested.emit("任务物品不能使用/丢弃")
		return
	Inventory.remove_item(item_id, 1)
	for stat_name in entry.get("effects", {}):
		GameState.change_stat(String(stat_name), int(entry["effects"][stat_name]))
	EventBus.toast_requested.emit("使用了%s" % entry.get("name", item_id))
	_refresh_hotbar()

func _build_cooking_panel() -> void:
	_cook_panel = PanelContainer.new()
	_cook_panel.set_anchors_preset(Control.PRESET_CENTER)
	_cook_panel.position = Vector2(-240, -200)
	_cook_panel.size = Vector2(480, 400)
	_cook_panel.visible = false
	$Root.add_child(_cook_panel)

func open_cooking() -> void:
	for child in _cook_panel.get_children():
		child.queue_free()
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_cook_panel.add_child(vbox)
	var title := Label.new()
	title.text = "灶台烹饪（点配方制作，Esc/再按E关闭）"
	title.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title)
	for recipe_id in ["grilled_fish", "vegetable_soup", "bamboo_shoot_soup"]:
		var recipe := DataRegistry.get_entry("recipes_cooking", recipe_id)
		var needs: Array[String] = []
		var can := true
		for ing in recipe.get("ingredients", []):
			var have := Inventory.count(String(ing["item_id"]))
			var need := int(ing["amount"])
			var iname: String = DataRegistry.get_entry("items", String(ing["item_id"])).get("name", ing["item_id"])
			needs.append("%s %d/%d" % [iname, have, need])
			if have < need:
				can = false
		var btn := Button.new()
		btn.text = "%s（%s）%s" % [recipe.get("name", recipe_id), " + ".join(needs), "" if can else "  材料不足"]
		btn.disabled = not can
		btn.custom_minimum_size = Vector2(0, 52)
		btn.add_theme_font_size_override("font_size", 22)
		var rid: String = recipe_id
		btn.pressed.connect(func() -> void: _cook_recipe(rid))
		vbox.add_child(btn)
	var close := Button.new()
	close.text = "离开灶台"
	close.pressed.connect(func() -> void: _cook_panel.visible = false)
	vbox.add_child(close)
	_cook_panel.visible = true
	_cook_panel.scale = Vector2(0.92, 0.92)
	create_tween().tween_property(_cook_panel, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _cook_recipe(recipe_id: String) -> void:
	var recipe := DataRegistry.get_entry("recipes_cooking", recipe_id)
	for ing in recipe.get("ingredients", []):
		Inventory.remove_item(String(ing["item_id"]), int(ing["amount"]))
	Inventory.add_item(String(recipe["result_item_id"]), int(recipe.get("result_amount", 1)))
	EventBus.toast_requested.emit("做好了%s（快捷栏按数字键吃）" % recipe.get("name", recipe_id))
	_refresh_hotbar()
	open_cooking()
