extends CharacterBody2D
## Player controller: movement, interaction lookup and placeholder attacks.
## Animation and combat feel will replace the placeholder polygon later.

@export var move_speed: float = 180.0
@export var interact_radius: float = 72.0

var facing: Vector2 = Vector2.DOWN
var _prompt_text: String = ""

@onready var body: Polygon2D = $Body
@onready var name_label: Label = $NameLabel

func _ready() -> void:
	add_to_group("player")
	name_label.text = GameState.player_name

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		facing = direction.normalized()
	velocity = direction * move_speed
	move_and_slide()
	_update_placeholder_facing()
	_update_prompt()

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
	EventBus.toast_requested.emit("木剑挥出（战斗系统占位）")

func _placeholder_dodge() -> void:
	global_position += facing * 42.0
	EventBus.toast_requested.emit("轻功闪避（占位）")

func _update_placeholder_facing() -> void:
	body.scale.x = -1.0 if facing.x < -0.1 else 1.0

func _eat() -> void:
	for food_id in ["grilled_fish", "vegetable_soup"]:
		if Inventory.remove_item(food_id, 1):
			var entry := DataRegistry.get_entry("items", food_id)
			for stat_name in entry.get("effects", {}):
				GameState.change_stat(String(stat_name), int(entry["effects"][stat_name]))
			EventBus.toast_requested.emit("吃了%s，饱食恢复" % entry.get("name", food_id))
			return
	EventBus.toast_requested.emit("背包里没有吃的，去灶台做饭吧")
