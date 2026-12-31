extends Control
## 游戏主页面：新的江湖 / 继续游戏 / 读取存档 / 回顾序章 / 设置 / 退出江湖
## 设计依据 docs/main-menu-design-v1.md；背景与标题卡为占位原画。

const GAME_SCENE := "res://scenes/main.tscn"
const SETTINGS_PATH := "user://settings.cfg"

var _music: AudioStreamPlayer
var _sfx: AudioStreamPlayer
var _settings_panel: PanelContainer
var _save_panel: PanelContainer
var _prologue_layer: Control
var _toast: Label
var _volumes := {"music": 0.8, "sfx": 0.9, "voice": 0.9}

func _ready() -> void:
	_load_settings()
	_build_background()
	_build_title()
	_build_menu()
	_build_settings_panel()
	_build_save_panel()
	_build_prologue_layer()
	_build_toast()
	_start_music()

# ---------- 构建 ----------
func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = load("res://assets/ui/main_menu_bg.webp")
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var shade := ColorRect.new()
	shade.color = Color(0.05, 0.08, 0.06, 0.35)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

func _build_title() -> void:
	var title := Label.new()
	title.text = "青溪江湖录"
	title.add_theme_font_size_override("font_size", 96)
	title.add_theme_color_override("font_color", Color(0.98, 0.94, 0.82))
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	title.add_theme_constant_override("shadow_offset_x", 3)
	title.add_theme_constant_override("shadow_offset_y", 3)
	title.position = Vector2(70, 60)
	add_child(title)
	var sub := Label.new()
	sub.text = "守一座谷，等一个人回来"
	sub.add_theme_font_size_override("font_size", 26)
	sub.add_theme_color_override("font_color", Color(0.9, 0.88, 0.75, 0.9))
	sub.position = Vector2(78, 175)
	add_child(sub)
	var ver := Label.new()
	ver.text = "原型版 v0.1"
	ver.add_theme_font_size_override("font_size", 18)
	ver.add_theme_color_override("font_color", Color(1, 1, 1, 0.65))
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.position = Vector2(-130, -40)
	add_child(ver)

func _plaque(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 56)
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_color_override("font_color", Color(0.96, 0.9, 0.76))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.85, 0.45))
	b.add_theme_color_override("font_disabled_color", Color(0.7, 0.68, 0.6, 0.5))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.23, 0.16, 0.1, 0.88)
	normal.border_color = Color(0.55, 0.42, 0.25)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(6)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.35, 0.24, 0.13, 0.95)
	hover.border_color = Color(0.95, 0.78, 0.4)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", hover)
	b.add_theme_stylebox_override("disabled", normal)
	b.pivot_offset = Vector2(150, 28)
	b.mouse_entered.connect(func() -> void:
		_play_sfx("ui_hover")
		create_tween().tween_property(b, "scale", Vector2(1.06, 1.06), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	b.mouse_exited.connect(func() -> void:
		create_tween().tween_property(b, "scale", Vector2.ONE, 0.14))
	return b

func _build_menu() -> void:
	var box := VBoxContainer.new()
	box.position = Vector2(80, 250)
	box.add_theme_constant_override("separation", 14)
	add_child(box)
	var items: Array = [
		["新的江湖", _on_new_game],
		["继续游戏", _on_continue],
		["读取存档", func() -> void: _toggle(_save_panel)],
		["回顾序章", _on_replay_prologue],
		["设置", func() -> void: _toggle(_settings_panel)],
		["退出江湖", func() -> void: get_tree().quit()],
	]
	for item in items:
		var b := _plaque(item[0])
		if item[0] == "继续游戏" and not SaveManager.has_save(1):
			b.disabled = true
		b.pressed.connect(item[1])
		box.add_child(b)

func _panel(title_text: String) -> Array:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.93, 0.87, 0.72, 0.97)
	style.border_color = Color(0.45, 0.33, 0.18)
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", style)
	panel.position = Vector2(560, 130)
	panel.custom_minimum_size = Vector2(560, 0)
	panel.visible = false
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var title := Label.new()
	title.text = title_text
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.25, 0.18, 0.1))
	box.add_child(title)
	return [panel, box]

func _dark_label(text: String, size: int = 22) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.3, 0.22, 0.13))
	return l

func _build_settings_panel() -> void:
	var parts := _panel("设置")
	_settings_panel = parts[0]
	var box: VBoxContainer = parts[1]
	for key in ["music", "sfx", "voice"]:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var names := {"music": "音乐音量", "sfx": "音效音量", "voice": "配音音量"}
		var label := _dark_label(names[key])
		label.custom_minimum_size.x = 130
		row.add_child(label)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = _volumes[key]
		slider.custom_minimum_size.x = 300
		slider.value_changed.connect(_on_volume_changed.bind(key))
		row.add_child(slider)
		box.add_child(row)
	var full := CheckBox.new()
	full.text = "全屏"
	full.add_theme_font_size_override("font_size", 22)
	full.add_theme_color_override("font_color", Color(0.3, 0.22, 0.13))
	full.toggled.connect(func(on: bool) -> void:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if on else DisplayServer.WINDOW_MODE_WINDOWED))
	box.add_child(full)
	var close := _plaque("确定")
	close.pressed.connect(func() -> void:
		_save_settings()
		_settings_panel.visible = false
		_play_sfx("ui_confirm"))
	box.add_child(close)

func _build_save_panel() -> void:
	var parts := _panel("读取存档")
	_save_panel = parts[0]
	var box: VBoxContainer = parts[1]
	for slot in range(1, 4):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var has := SaveManager.has_save(slot)
		var label := _dark_label("存档位 %d%s" % [slot, "" if has else "（空）"])
		label.custom_minimum_size.x = 220
		row.add_child(label)
		var load_btn := _plaque("读取")
		load_btn.custom_minimum_size = Vector2(140, 48)
		load_btn.disabled = not has
		load_btn.pressed.connect(_on_load_slot.bind(slot))
		row.add_child(load_btn)
		box.add_child(row)
	var close := _plaque("返回")
	close.pressed.connect(func() -> void:
		_save_panel.visible = false
		_play_sfx("ui_cancel"))
	box.add_child(close)

func _build_prologue_layer() -> void:
	_prologue_layer = Control.new()
	_prologue_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_layer.visible = false
	add_child(_prologue_layer)
	var img := TextureRect.new()
	img.texture = load("res://assets/ui/prologue_title_card.webp")
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	_prologue_layer.add_child(img)
	var hint := Label.new()
	hint.text = "序章《残碑》制作中，点击任意处返回"
	hint.add_theme_font_size_override("font_size", 24)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.position = Vector2(-220, -60)
	_prologue_layer.add_child(hint)
	_prologue_layer.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_prologue_layer.visible = false)

func _build_toast() -> void:
	_toast = Label.new()
	_toast.add_theme_font_size_override("font_size", 22)
	_toast.add_theme_color_override("font_color", Color(1, 0.95, 0.8))
	_toast.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.position = Vector2(-200, -50)
	add_child(_toast)

# ---------- 行为 ----------
func _toggle(panel: PanelContainer) -> void:
	_play_sfx("ui_confirm")
	var show := not panel.visible
	_settings_panel.visible = false
	_save_panel.visible = false
	panel.visible = show

func _on_new_game() -> void:
	_play_sfx("ui_confirm")
	GameFlow.start_new_game()

func _on_replay_prologue() -> void:
	_play_sfx("ui_confirm")
	GameFlow.replay_prologue()

func _on_continue() -> void:
	_on_load_slot(1)

func _on_load_slot(slot: int) -> void:
	_play_sfx("ui_load")
	GameFlow.continue_game(slot)

func _on_volume_changed(value: float, key: String) -> void:
	_volumes[key] = value
	_apply_volumes()

func _apply_volumes() -> void:
	if _music:
		_music.volume_db = linear_to_db(maxf(_volumes["music"], 0.001))
	if _sfx:
		_sfx.volume_db = linear_to_db(maxf(_volumes["sfx"], 0.001))

func _start_music() -> void:
	_music = AudioStreamPlayer.new()
	var stream := load("res://assets/audio/music/mus_title_qingxi.ogg") as AudioStreamOggVorbis
	if stream:
		stream.loop = true
		_music.stream = stream
	add_child(_music)
	_sfx = AudioStreamPlayer.new()
	add_child(_sfx)
	_apply_volumes()
	_music.play()

func _play_sfx(id: String) -> void:
	if _sfx == null:
		return
	var stream := load("res://assets/audio/ui/%s.wav" % id) as AudioStream
	if stream:
		_sfx.stream = stream
		_sfx.play()

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) == OK:
		for key in _volumes:
			_volumes[key] = float(cfg.get_value("audio", key, _volumes[key]))

func _save_settings() -> void:
	var cfg := ConfigFile.new()
	for key in _volumes:
		cfg.set_value("audio", key, _volumes[key])
	cfg.save(SETTINGS_PATH)
