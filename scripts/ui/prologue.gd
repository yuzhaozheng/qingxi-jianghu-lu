extends Control
## 序章《残碑》静态分镜动画（70~85 秒）：黑场 -> 6 镜头 -> 标题卡。
## 1.5 秒后可跳过（点击/空格/Esc）。结束：新游戏进第一章，回顾回主菜单。
## 依据 docs/prologue-script-v1.md 与 docs/prologue-placeholder-design-v1.md。

const MENU_SCENE := "res://scenes/ui/main_menu.tscn"
const GAME_SCENE := "res://scenes/main.tscn"
const VOICE_LEAD := 1.2
const STELE_CRACK_VOICE_OFFSET := 3.65

# [开始秒, 图片(空=黑场), 字幕, 旁白起点秒, 旁白终点秒]
# 旁白文件按六句连续录制；每个镜头只播放对应片段，避免整段旁白一路播放造成错位。
const SHOTS: Array = [
	[0.0, "", "", -1.0, -1.0],
	[6.0, "res://assets/ui/prologue/prologue-shot01-demon-tide-v1.jpg", "三百年前，妖潮席卷人间。", 0.00, 3.40],
	[16.0, "res://assets/ui/prologue/prologue-shot02-five-steles-v1.jpg", "一位剑仙立下五座镇灵碑，将天下灵脉镇于碑下。", 4.08, 10.30],
	[29.0, "res://assets/ui/prologue/prologue-shot03-three-hundred-years-v1.jpg", "从此，世间再无仙。武学成了江湖新的秩序。", 10.92, 16.70],
	[39.0, "res://assets/ui/prologue/prologue-shot04-cracked-stele-v1.jpg", "三百年后，最后一座完整的镇灵碑裂开了。", 17.50, 22.08],
	[54.0, "res://assets/ui/prologue/prologue-shot05-half-jade-v1.jpg", "有人看见灾祸，有人看见长生。", 22.72, 26.44],
	[66.0, "res://assets/ui/prologue/prologue-shot06-morning-light-v1.jpg", "而在青溪谷的一间破屋里，一个人睁开了眼。", 27.12, 32.64],
	[78.0, "res://assets/ui/prologue_title_card.webp", "", -1.0, -1.0],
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
var _particles: CPUParticles2D
var _sweep: ColorRect
var _glow: ColorRect
var _sub_full := ""
var _sub_shown := 0.0
var _sub_cue_time := -1.0

var _voice: AudioStreamPlayer
var _voice_cue_time := -1.0
var _voice_stop_time := -1.0
var _voice_cue_shot := -1
var _sfx_cue_time := -1.0
var _sfx_cue_shot := -1

var _textures := {}

func _ready() -> void:
	for shot in SHOTS:
		if shot[1] != "":
			_textures[shot[1]] = load(shot[1])
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(black)
	_img_a = _make_image()
	_img_b = _make_image()
	_build_effects()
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
	_voice = AudioStreamPlayer.new()
	_voice.stream = load("res://assets/audio/voice/prologue_narration.mp3")
	add_child(_voice)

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
	_update_timed_cues()
	# Ken Burns 缓慢推近
	var front := _img_a if _front_is_a else _img_b
	var shot_start: float = SHOTS[_shot_index][0]
	var shot_end: float = SHOTS[_shot_index + 1][0] if _shot_index + 1 < SHOTS.size() else TOTAL
	var p := clampf((_time - shot_start) / maxf(shot_end - shot_start, 0.1), 0.0, 1.0)
	var s := lerpf(1.05, 1.22, p)
	front.scale = Vector2(s, s)
	var dir := 1.0 if _shot_index % 2 == 0 else -1.0
	front.position = Vector2(dir * lerpf(24.0, -24.0, p), lerpf(10.0, -14.0, p))
	# 光影扫过 + 呼吸暗角
	_sweep.position.x = lerpf(-500.0, 1500.0, p)
	_glow.color.a = 0.10 + 0.07 * sin(_time * 1.4)
	# 字幕跟随对应旁白一起进入，并逐字浮现
	if _sub_cue_time >= 0.0:
		if _time >= _sub_cue_time:
			_sub_cue_time = -1.0
	elif _sub_shown < _sub_full.length():
		_sub_shown += delta * 9.0
		_subtitle.text = _sub_full.substr(0, int(_sub_shown))
	if _time >= TOTAL:
		_finish()

func _show_shot(idx: int) -> void:
	var path: String = SHOTS[idx][1]
	var voice_start: float = SHOTS[idx][3]
	_sub_full = SHOTS[idx][2]
	_sub_shown = 0.0
	_subtitle.text = ""
	_voice_cue_time = -1.0
	_voice_cue_shot = -1
	_sfx_cue_time = -1.0
	_sfx_cue_shot = -1
	if _voice.playing:
		_voice.stop()
	_voice_stop_time = -1.0
	if voice_start >= 0.0:
		_voice_cue_time = _time + VOICE_LEAD
		_voice_cue_shot = idx
		_sub_cue_time = _voice_cue_time
		if idx == 4:
			_sfx_cue_time = _voice_cue_time + STELE_CRACK_VOICE_OFFSET
			_sfx_cue_shot = idx
		elif idx == 5:
			_sfx_cue_time = _voice_cue_time + 0.15
			_sfx_cue_shot = idx
	else:
		_sub_cue_time = _time
	_set_particle_mood(idx)
	var incoming := _img_b if _front_is_a else _img_a
	var outgoing := _img_a if _front_is_a else _img_b
	_front_is_a = not _front_is_a
	if path == "":
		incoming.texture = null
	else:
		incoming.texture = _textures.get(path)
	incoming.scale = Vector2(1.05, 1.05)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(incoming, "modulate:a", 1.0, 1.6)
	tween.tween_property(outgoing, "modulate:a", 0.0, 1.6)
func _update_timed_cues() -> void:
	if _voice_cue_time >= 0.0 and _time >= _voice_cue_time:
		var voice_start: float = SHOTS[_voice_cue_shot][3]
		var voice_end: float = SHOTS[_voice_cue_shot][4]
		_voice.play(voice_start)
		_voice_stop_time = _time + maxf(voice_end - voice_start, 0.0)
		_voice_cue_time = -1.0
		_voice_cue_shot = -1
	if _voice_stop_time >= 0.0 and _time >= _voice_stop_time:
		_voice.stop()
		_voice_stop_time = -1.0
	if _sfx_cue_time >= 0.0 and _time >= _sfx_cue_time:
		_trigger_shot_sfx(_sfx_cue_shot)
		_sfx_cue_time = -1.0
		_sfx_cue_shot = -1

func _trigger_shot_sfx(idx: int) -> void:
	var sfx_path := ""
	var flash_color := Color.TRANSPARENT
	match idx:
		4:
			sfx_path = "res://assets/audio/sfx/sfx_stele_crack.wav"
			flash_color = Color(0.65, 0.35, 1.0, 0.35)
		5:
			sfx_path = "res://assets/audio/sfx/sfx_jade_resonate.wav"
			flash_color = Color(0.4, 0.95, 0.8, 0.22)
	if sfx_path == "":
		return
	var sfx := AudioStreamPlayer.new()
	sfx.stream = load(sfx_path)
	add_child(sfx)
	sfx.finished.connect(sfx.queue_free)
	sfx.play()
	if flash_color.a > 0.0:
		_flash(flash_color)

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
	_voice_cue_time = -1.0
	_voice_stop_time = -1.0
	_sfx_cue_time = -1.0
	if _voice.playing:
		_voice.stop()
	GameState.world_state["seen_prologue"] = true
	var replay := bool(GameState.world_state.get("prologue_replay", false))
	GameState.world_state.erase("prologue_replay")
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 1.0, 0.8)
	tween.tween_callback(func() -> void:
		get_tree().change_scene_to_file(MENU_SCENE if replay else GAME_SCENE))

func _build_effects() -> void:
	# 漂浮粒子层：火星/灵气微粒/落叶，按镜头换颜色与方向
	_particles = CPUParticles2D.new()
	_particles.amount = 90
	_particles.lifetime = 6.0
	_particles.preprocess = 6.0
	_particles.position = Vector2(640, 720)
	_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_particles.emission_rect_extents = Vector2(680, 20)
	_particles.direction = Vector2(0.25, -1)
	_particles.spread = 35.0
	_particles.initial_velocity_min = 18.0
	_particles.initial_velocity_max = 55.0
	_particles.gravity = Vector2(6, -12)
	_particles.scale_amount_min = 1.5
	_particles.scale_amount_max = 3.5
	_particles.color = Color(1.0, 0.75, 0.4, 0.75)
	add_child(_particles)
	# 斜向光带扫过画面
	_sweep = ColorRect.new()
	_sweep.color = Color(1.0, 0.95, 0.8, 0.07)
	_sweep.size = Vector2(340, 1100)
	_sweep.position = Vector2(-500, -180)
	_sweep.rotation_degrees = 18.0
	_sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sweep)
	# 呼吸光晕/暗角层
	_glow = ColorRect.new()
	_glow.color = Color(0.05, 0.02, 0.1, 0.1)
	_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glow)

func _set_particle_mood(idx: int) -> void:
	match idx:
		1: # 妖潮：橙红火星上飘
			_particles.color = Color(1.0, 0.55, 0.25, 0.85)
			_particles.direction = Vector2(0.4, -1)
			_particles.amount = 130
		2: # 五碑：金色微粒
			_particles.color = Color(1.0, 0.85, 0.5, 0.7)
			_particles.amount = 80
		3: # 江湖：落叶感，横向漂
			_particles.color = Color(0.75, 0.85, 0.55, 0.65)
			_particles.direction = Vector2(1, -0.25)
			_particles.amount = 70
		4: # 碑裂：紫色灵气
			_particles.color = Color(0.72, 0.4, 1.0, 0.9)
			_particles.direction = Vector2(0.15, -1)
			_particles.amount = 150
		5: # 青玉：青绿光点
			_particles.color = Color(0.45, 0.95, 0.8, 0.85)
			_particles.amount = 90
		6: # 晨光：暖黄尘光
			_particles.color = Color(1.0, 0.9, 0.65, 0.7)
			_particles.amount = 80
		_:
			_particles.amount = 40

func _flash(color: Color) -> void:
	var f := ColorRect.new()
	f.color = color
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(f)
	var tween := create_tween()
	tween.tween_property(f, "color:a", 0.0, 1.4)
	tween.tween_callback(f.queue_free)
