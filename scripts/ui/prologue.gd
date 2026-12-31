extends Control
## 序章《残碑》静态分镜动画（70~85 秒）：黑场 -> 6 镜头 -> 标题卡。
## 1.5 秒后可跳过（点击/空格/Esc）。结束：新游戏进第一章，回顾回主菜单。
## 依据 docs/prologue-script-v1.md 与 docs/prologue-placeholder-design-v1.md。

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const GAME_SCENE := "res://scenes/main.tscn"

# [开始秒, 图片(空=黑场), 字幕]
const SHOTS: Array = [
	[0.0, "", ""],
	[6.0, "res://assets/ui/prologue/prologue-shot01-demon-tide-v1.webp", "三百年前，妖潮席卷人间。"],
	[16.0, "res://assets/ui/prologue/prologue-shot02-five-steles-v1.webp", "一位剑仙立下五座镇灵碑，将天下灵脉镇于碑下。"],
	[29.0, "res://assets/ui/prologue/prologue-shot03-three-hundred-years-v1.webp", "从此，世间再无仙。武学成了江湖新的秩序。"],
	[39.0, "res://assets/ui/prologue/prologue-shot04-cracked-stele-v1.webp", "三百年后，最后一座完整的镇灵碑裂开了。"],
	[54.0, "res://assets/ui/prologue/prologue-shot05-half-jade-v1.webp", "有人看见灾祸，有人看见长生。"],
	[66.0, "res://assets/ui/prologue/prologue-shot06-morning-light-v1.webp", "而在青溪谷的一间破屋里，一个人睁开了眼。"],
	[78.0, "res://assets/ui/prologue_title_card.webp", ""],
]
const TOTAL := 84.0

var _time := 0.0
var _shot_index := -1
var _finished := false
var _img_a: TextureRect
var _img_b: TextureRect
var _front_is_a := true
var _subtitle: Label
var _skip_hint: Label
var _fade: ColorRect

func _ready() -> void:
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	_img_a = _make_image()
	_img_b = _make_image()
	_subtitle = Label.new()
	_subtitle.add_theme_font_size_override("font_size", 32)
	_subtitle.add_theme_color_override("font_color", Color(0.97, 0.94, 0.86))
	_subtitle.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	_subtitle.add_theme_constant_override("shadow_offset_x", 2)
	_subtitle.add_theme_constant_override("shadow_offset_y", 2)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_subtitle.position.y = -90
	add_child(_subtitle)
	_skip_hint = Label.new()
	_skip_hint.text = "点击 / 空格 跳过"
	_skip_hint.add_theme_font_size_override("font_size", 18)
	_skip_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
	_skip_hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skip_hint.position = Vector2(-190, -44)
	_skip_hint.visible = false
	add_child(_skip_hint)
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	_start_audio()

func _make_image() -> TextureRect:
	var img := TextureRect.new()
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.set_anchors_preset(Control.PRESET_FULL_RECT)
	img.modulate.a = 0.0
	img.pivot_offset = Vector2(640, 360)
	add_child(img)
	return img

func _start_audio() -> void:
	var music := AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/music/mus_prologue_legend.ogg")
	music.volume_db = -14.0
	add_child(music)
	music.play()
	var amb := AudioStreamPlayer.new()
	var amb_stream := load("res://assets/audio/ambience/amb_stream.ogg") as AudioStreamOggVorbis
	if amb_stream:
		amb_stream.loop = true
	amb.stream = amb_stream
	amb.volume_db = -18.0
	add_child(amb)
	amb.play()
	var voice := AudioStreamPlayer.new()
	voice.stream = load("res://assets/audio/voice/prologue_narration.mp3")
	add_child(voice)
	# 旁白在镜头 1 出现后稍延迟进入；句间留白由镜头停留承接
	get_tree().create_timer(7.0).timeout.connect(func() -> void:
		if not _finished:
			voice.play())

func _process(delta: float) -> void:
	if _finished:
		return
	_time += delta
	if _time > 1.5:
		_skip_hint.visible = true
	var idx := 0
	for i in SHOTS.size():
		if _time >= SHOTS[i][0]:
			idx = i
	if idx != _shot_index:
		_shot_index = idx
		_show_shot(idx)
	# Ken Burns 缓慢推近
	var front := _img_a if _front_is_a else _img_b
	var shot_start: float = SHOTS[_shot_index][0]
	var shot_end: float = SHOTS[_shot_index + 1][0] if _shot_index + 1 < SHOTS.size() else TOTAL
	var p := clampf((_time - shot_start) / maxf(shot_end - shot_start, 0.1), 0.0, 1.0)
	var s := lerpf(1.02, 1.1, p)
	front.scale = Vector2(s, s)
	if _time >= TOTAL:
		_finish()

func _show_shot(idx: int) -> void:
	var path: String = SHOTS[idx][1]
	_subtitle.text = SHOTS[idx][2]
	var incoming := _img_b if _front_is_a else _img_a
	var outgoing := _img_a if _front_is_a else _img_b
	_front_is_a = not _front_is_a
	if path == "":
		incoming.texture = null
	else:
		incoming.texture = load(path)
	incoming.scale = Vector2(1.02, 1.02)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(incoming, "modulate:a", 1.0, 1.6)
	tween.tween_property(outgoing, "modulate:a", 0.0, 1.6)
	if idx == 4:
		# 碑裂镜头：石裂声
		var sfx := AudioStreamPlayer.new()
		sfx.stream = load("res://assets/audio/sfx/sfx_stele_crack.wav")
		add_child(sfx)
		sfx.play()
	if idx == 5:
		var sfx := AudioStreamPlayer.new()
		sfx.stream = load("res://assets/audio/sfx/sfx_jade_resonate.wav")
		add_child(sfx)
		sfx.play()

func _unhandled_input(event: InputEvent) -> void:
	if _finished or _time <= 1.5:
		return
	if (event is InputEventMouseButton and event.pressed) \
			or (event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER]):
		_finish()

func _finish() -> void:
	if _finished:
		return
	_finished = true
	GameState.world_state["seen_prologue"] = true
	var replay := bool(GameState.world_state.get("prologue_replay", false))
	GameState.world_state.erase("prologue_replay")
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.8)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(MENU_SCENE if replay else GAME_SCENE))
