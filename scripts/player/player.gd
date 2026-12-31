extends CharacterBody2D
## Player controller: movement, interaction lookup and placeholder attacks.
## Animation and combat feel will replace the placeholder polygon later.

@export var move_speed: float = 180.0
@export var interact_radius: float = 72.0

var facing: Vector2 = Vector2.DOWN
var _prompt_text: String = ""

@onready var body: Sprite2D = $Body
@onready var name_label: Label = $NameLabel

func _ready() -> void:
	add_to_group("player")
	add_child(_sfx)
	_dust = CPUParticles2D.new()
	_dust.amount = 14
	_dust.lifetime = 0.45
	_dust.position = Vector2(0, 16)
	_dust.direction = Vector2(0, -1)
	_dust.spread = 70.0
	_dust.initial_velocity_min = 12.0
	_dust.initial_velocity_max = 34.0
	_dust.gravity = Vector2(0, -18)
	_dust.scale_amount_min = 1.6
	_dust.scale_amount_max = 3.0
	_dust.color = Color(0.85, 0.8, 0.66, 0.5)
	_dust.emitting = false
	add_child(_dust)
	_ring = Node2D.new()
	_ring.z_index = 5
	var ring_poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in range(33):
		var a := TAU * i / 32.0
		pts.append(Vector2(cos(a), sin(a)) * 44.0)
	ring_poly.polygon = pts
	ring_poly.color = Color(1.0, 0.85, 0.4, 0.28)
	_ring.add_child(ring_poly)
	_ring.visible = false
	get_parent().add_child.call_deferred(_ring)
	name_label.text = GameState.player_name
	match GameState.player_appearance:
		"suyi": body.modulate = Color(1.08, 1.05, 0.95)
		"hongyi": body.modulate = Color(1.12, 0.82, 0.8)
		_: body.modulate = Color.WHITE

var _step_timer := 0.0
var _sfx := AudioStreamPlayer.new()
var _dust: CPUParticles2D
var _ring: Node2D
var _combo := 0

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		facing = direction.normalized()
	var running := Input.is_key_pressed(KEY_SHIFT)
	var target := direction * move_speed * (1.65 if running else 1.0)
	# 加速度/摩擦：起步快、停步滑一小段，不再僵硬启停
	var rate := 1400.0 if direction != Vector2.ZERO else 1100.0
	velocity = velocity.move_toward(target, rate * delta)
	move_and_slide()
	_update_placeholder_facing()
	_update_prompt()
	_update_feel(delta, running)

func _update_feel(delta: float, running: bool) -> void:
	var speed := velocity.length()
	if _dust:
		_dust.emitting = speed > 60.0
	if speed > 40.0:
		_step_timer -= delta * (1.6 if running else 1.0)
		if _step_timer <= 0.0:
			_step_timer = 0.34
			_play_sfx("sfx_step_grass", -16.0)
	# 镜头前瞻：朝移动方向提前看一点
	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam:
		cam.offset = cam.offset.lerp(velocity * 0.16, delta * 4.0)
	# 交互高亮圈跟随最近交互点并呼吸
	var nearest := _nearest_interactable()
	if _ring:
		_ring.visible = nearest != null
		if nearest:
			_ring.global_position = nearest.global_position + Vector2(0, 10)
			var pulse := 1.0 + sin(Time.get_ticks_msec() / 180.0) * 0.08
			_ring.scale = Vector2(pulse, pulse * 0.45)

func _play_sfx(sfx_name: String, volume_db := -6.0) -> void:
	_sfx.stream = load("res://assets/audio/sfx/%s.wav" % sfx_name)
	_sfx.volume_db = volume_db
	_sfx.pitch_scale = randf_range(0.94, 1.06)
	_sfx.play()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_try_interact()
	elif event.is_action_pressed("attack"):
		_placeholder_attack()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F:
		_eat()
	elif event.is_action_pressed("dodge"):
		_placeholder_dodge()

func _nearest_interactable() -> Node2D:
	var nearest: Node2D = null
	var nearest_distance := interact_radius
	for node in get_tree().get_nodes_in_group("interactable"):
		if node is Node2D and node.has_method("can_interact") and node.can_interact():
			var distance := global_position.distance_to(node.global_position)
			if distance <= nearest_distance:
				nearest = node
				nearest_distance = distance
	return nearest

func _update_prompt() -> void:
	var nearest := _nearest_interactable()
	var text := ""
	if nearest != null:
		text = String(nearest.get("prompt"))
	if text != _prompt_text:
		_prompt_text = text
		EventBus.interact_prompt_changed.emit(text)

func _try_interact() -> void:
	var nearest := _nearest_interactable()
	if nearest != null:
		nearest.interact(self)
	else:
		EventBus.toast_requested.emit("附近没有可交互的东西")

func _placeholder_attack() -> void:
	_combo = _combo % 3 + 1
	_play_sfx("sfx_sword_swing_%d" % _combo, -8.0)
	velocity += facing * 130.0 # 出招前冲
	# 挥剑弧光
	var arc := Polygon2D.new()
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in range(9):
		var a := facing.angle() + lerpf(-1.15, 1.15, i / 8.0)
		pts.append(Vector2(cos(a), sin(a)) * 78.0)
	arc.polygon = pts
	arc.color = Color(0.85, 0.97, 1.0, 0.55)
	arc.position = Vector2(0, -14)
	add_child(arc)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(arc, "modulate:a", 0.0, 0.18)
	tween.tween_property(arc, "scale", Vector2(1.25, 1.25), 0.18)
	tween.chain().tween_callback(arc.queue_free)
	# 身体前倾
	var lean := create_tween()
	lean.tween_property(body, "rotation", facing.x * 0.14, 0.07)
	lean.tween_property(body, "rotation", 0.0, 0.16)

func _placeholder_dodge() -> void:
	_play_sfx("sfx_dodge", -10.0)
	velocity = facing * 520.0 # 冲刺式闪避，带摩擦滑行
	for i in range(3):
		var ghost := Sprite2D.new()
		ghost.texture = body.texture
		ghost.scale = body.scale
		ghost.modulate = Color(0.7, 0.95, 1.0, 0.4 - i * 0.12)
		ghost.global_position = global_position + body.position - facing * i * 22.0
		get_parent().add_child(ghost)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(ghost, "modulate:a", 0.0, 0.32)
		tween.chain().tween_callback(ghost.queue_free)

var _sprites := {}
var _bob := 0.0

func _update_placeholder_facing() -> void:
	if _sprites.is_empty():
		for key in ["idle_down", "walk_down", "walk_left", "walk_right", "idle_up"]:
			_sprites[key] = load("res://assets/sprites/%s/%s.png" % ["player_female" if GameState.player_gender == "female" else "player", key])
	var moving := velocity.length() > 1.0
	var key := "idle_down"
	if absf(facing.x) > absf(facing.y):
		key = "walk_left" if facing.x < 0 else "walk_right"
	elif facing.y < -0.1:
		key = "idle_up"
	elif moving:
		key = "walk_down"
	body.texture = _sprites[key]
	# 动作补帧：单帧精灵用 8 相位程序化补间（起伏/挤压拉伸/左右倾/呼吸）
	if moving:
		_bob += 0.32
		var phase := sin(_bob)
		body.position.y = -20.0 - absf(phase) * 4.5
		body.scale = Vector2(0.22 * (1.0 + phase * 0.045), 0.22 * (1.0 - phase * 0.055))
		body.rotation = phase * 0.045
	else:
		_bob += 0.045 # 待机呼吸
		var breath := sin(_bob)
		body.position.y = -20.0 - breath * 1.2
		body.scale = Vector2(0.22 * (1.0 + breath * 0.012), 0.22 * (1.0 + breath * 0.02))
		body.rotation = lerpf(body.rotation, 0.0, 0.2)

func _eat() -> void:
	for food_id in ["grilled_fish", "vegetable_soup"]:
		if Inventory.remove_item(food_id, 1):
			var entry := DataRegistry.get_entry("items", food_id)
			for stat_name in entry.get("effects", {}):
				GameState.change_stat(String(stat_name), int(entry["effects"][stat_name]))
			EventBus.toast_requested.emit("吃了%s，饱食恢复" % entry.get("name", food_id))
			return
	EventBus.toast_requested.emit("背包里没有吃的，去灶台做饭吧")
