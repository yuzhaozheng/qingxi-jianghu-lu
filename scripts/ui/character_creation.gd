extends Control
## 第一章标题卡 -> 角色创建（性别/姓名）-> 破屋醒来（main 场景，出生点在破屋前）。

const GAME_SCENE := "res://scenes/main.tscn"
var _gender := "male"
var _appearance := "qingyi"
var _appearance_btns := {}
var _name_edit: LineEdit
var _male_btn: Button
var _female_btn: Button
var _preview: TextureRect
var _bg: TextureRect
var _time := 0.0
var _particles: CPUParticles2D

func _ready() -> void:
	_bg = TextureRect.new()
	var bg := _bg
	bg.texture = load("res://assets/tilesets/qingxi_valley_master.jpg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.12, 0.12, 0.14) # 黑场标题
	add_child(bg)
	# 第一章标题
	var title := Label.new()
	title.text = "第一章 · 青溪初醒"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.97, 0.93, 0.82))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-300, -160)
	title.size = Vector2(600, 220)
	add_child(title)
	var panel := _build_panel()
	panel.modulate.a = 0.0
	add_child(panel)
	# 动态展示：标题浮入、粒子漂浮、背景慢移、预览上下浮动
	title.modulate.a = 0.0
	title.position.y += 36
	_particles = CPUParticles2D.new()
	_particles.amount = 70
	_particles.lifetime = 7.0
	_particles.preprocess = 7.0
	_particles.position = Vector2(640, 730)
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(680, 16)
	_particles.direction = Vector2(0.2, -1)
	_particles.spread = 30.0
	_particles.initial_velocity_min = 14.0
	_particles.initial_velocity_max = 42.0
	_particles.gravity = Vector2(4, -8)
	_particles.scale_amount_min = 1.5
	_particles.scale_amount_max = 3.2
	_particles.color = Color(1.0, 0.88, 0.6, 0.75)
	add_child(_particles)
	var intro := create_tween().set_parallel(true)
	intro.tween_property(title, "modulate:a", 1.0, 1.1)
	intro.tween_property(title, "position:y", title.position.y - 36, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tween := create_tween()
	tween.tween_interval(2.6)
	tween.tween_property(title, "modulate:a", 0.0, 0.8)
	tween.parallel().tween_property(_bg, "modulate", Color(0.55, 0.55, 0.6), 0.8)
	tween.tween_property(panel, "modulate:a", 1.0, 0.8)
	tween.tween_callback(func() -> void: GameFlow.stage = GameFlow.Stage.CHARACTER_CREATION)

func _build_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-280, -260)
	panel.size = Vector2(560, 520)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.96, 0.92, 0.82, 0.96)
	style.corner_radius_top_left = 16
	style.corner_radius_top_right = 16
	style.corner_radius_bottom_left = 16
	style.corner_radius_bottom_right = 16
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 32
	style.content_margin_bottom = 32
	panel.add_theme_stylebox_override("panel", style)
	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)
	var heading := Label.new()
	heading.text = "你是谁？"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 36)
	heading.add_theme_color_override("font_color", Color(0.25, 0.18, 0.12))
	vbox.add_child(heading)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(0, 190)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vbox.add_child(_preview)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	_male_btn = _choice_button("少年", func() -> void: _set_gender("male"))
	_female_btn = _choice_button("少女", func() -> void: _set_gender("female"))
	row.add_child(_male_btn)
	row.add_child(_female_btn)
	vbox.add_child(row)
	_name_edit = LineEdit.new()
	_name_edit.placeholder_text = "输入姓名（留空则为无名客）"
	_name_edit.max_length = 8
	_name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_edit.add_theme_font_size_override("font_size", 26)
	var app_row := HBoxContainer.new()
	app_row.alignment = BoxContainer.ALIGNMENT_CENTER
	app_row.add_theme_constant_override("separation", 16)
	for pair in [["qingyi", "青衣"], ["suyi", "素衣"], ["hongyi", "红衣"]]:
		var key: String = pair[0]
		var btn := _choice_button(pair[1], func() -> void: _set_appearance(key))
		btn.custom_minimum_size = Vector2(110, 44)
		_appearance_btns[key] = btn
		app_row.add_child(btn)
	vbox.add_child(app_row)
	vbox.add_child(_name_edit)
	var start := _choice_button("睁开眼", _start_game)
	start.custom_minimum_size = Vector2(0, 56)
	vbox.add_child(start)
	_set_gender("male")
	return panel

func _choice_button(text: String, on_pressed: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(150, 48)
	btn.add_theme_font_size_override("font_size", 26)
	btn.pressed.connect(on_pressed)
	return btn

func _set_gender(gender: String) -> void:
	_gender = gender
	_preview.texture = load("res://assets/sprites/%s/idle_down.png" % ("player_female" if gender == "female" else "player"))
	_male_btn.modulate = Color(1.15, 1.05, 0.8) if gender == "male" else Color(0.75, 0.75, 0.75)
	_female_btn.modulate = Color(1.15, 1.05, 0.8) if gender == "female" else Color(0.75, 0.75, 0.75)

func _set_appearance(key: String) -> void:
	_appearance = key
	for k in _appearance_btns:
		_appearance_btns[k].modulate = Color(1.15, 1.05, 0.8) if k == key else Color(0.75, 0.75, 0.75)
	match key:
		"suyi": _preview.modulate = Color(1.08, 1.05, 0.95)
		"hongyi": _preview.modulate = Color(1.12, 0.82, 0.8)
		_: _preview.modulate = Color.WHITE

func _start_game() -> void:
	var entered := _name_edit.text.strip_edges()
	GameFlow.on_character_created(_gender, entered if entered != "" else "无名客", _appearance)

func _process(delta: float) -> void:
	_time += delta
	if _bg:
		_bg.position.x = sin(_time * 0.07) * 18.0
		_bg.scale = Vector2.ONE * (1.04 + sin(_time * 0.05) * 0.015)
	if _preview and _preview.visible:
		_preview.position.y = sin(_time * 2.2) * 5.0
