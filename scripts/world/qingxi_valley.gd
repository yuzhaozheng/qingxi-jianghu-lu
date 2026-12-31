extends Node2D
## Stage 1 Qingxi Valley: 2.5D oblique placeholder scene.
## Ground is drawn flat (z_index -100); buildings/trees are facade props
## added to the y-sorted world container so the player walks behind them.
## Layout: stele north, broken house west, stream centre-east with a
## stone bridge, herb field east, bamboo gate south.

const WORLD_RECT := Rect2(-800, -540, 1600, 1080)
const InteractableScript := preload("res://scripts/world/interactable.gd")

func _ready() -> void:
	z_index = -100
	var ground := Sprite2D.new()
	ground.texture = load("res://assets/tilesets/qingxi_valley_master.jpg")
	ground.scale = Vector2(1600.0 / 2048.0, 1080.0 / 1152.0)
	add_child(ground)
	_build_world.call_deferred()

const ZONES := {
	"生活区": Rect2(-800, -300, 560, 620),
	"农耕区": Rect2(360, -340, 440, 420),
	"生产区": Rect2(-420, 80, 620, 360),
	"谷口": Rect2(-320, 380, 640, 160),
	"修炼区": Rect2(-760, -540, 420, 260),
	"镇灵碑区": Rect2(-260, -540, 520, 240),
}

func _build_tilemap_zones(world: Node) -> void:
	# TileMapLayer 地面分区层：32px 瓦片，按区域铺不同色调（正式瓦片图集替换点）
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.10))
	var tex := ImageTexture.create_from_image(img)
	var tile_set := TileSet.new()
	tile_set.tile_size = Vector2i(32, 32)
	var src := TileSetAtlasSource.new()
	src.texture = tex
	src.texture_region_size = Vector2i(32, 32)
	src.create_tile(Vector2i(0, 0))
	tile_set.add_source(src, 0)
	var layer := TileMapLayer.new()
	layer.tile_set = tile_set
	layer.z_index = -90
	var tints := [Color(1, 0.9, 0.7), Color(0.7, 1, 0.7), Color(1, 0.8, 0.6), Color(0.8, 0.9, 1), Color(0.85, 0.8, 1), Color(0.75, 0.95, 1)]
	var zi := 0
	for zone_name in ZONES:
		var rect: Rect2 = ZONES[zone_name]
		for tx in range(int(rect.position.x / 32), int(rect.end.x / 32)):
			for ty in range(int(rect.position.y / 32), int(rect.end.y / 32)):
				layer.set_cell(Vector2i(tx, ty), 0, Vector2i(0, 0))
		var label := Label.new()
		label.text = zone_name
		label.position = rect.position + Vector2(14, 10)
		label.add_theme_font_size_override("font_size", 20)
		label.add_theme_color_override("font_color", Color(1, 1, 1, 0.55))
		label.z_index = -89
		world.add_child(label)
		zi += 1
	world.add_child(layer)

func _build_facades(world: Node) -> void:
	# Y 排序遮挡层：树冠/屋顶前檐作为独立精灵，玩家走到其后会被遮住
	# 树冠遮挡待正式分层素材，暂不放色块
	# 屋顶修缮视觉：修好后显示新瓦面，未修显示破洞
	var roof := Polygon2D.new()
	roof.name = "RoofVisual"
	roof.position = Vector2(-520, -60)
	roof.polygon = PackedVector2Array([Vector2(-150, -118), Vector2(0, -198), Vector2(150, -118), Vector2(110, -104), Vector2(-110, -104)])
	roof.color = Color(0.45, 0.32, 0.22, 0.95) if GameState.has_flag("roof_repaired") else Color(0.3, 0.22, 0.16, 0.55)
	roof.add_to_group("roof_visual")
	world.add_child(roof)

func _build_world() -> void:
	var world := get_parent()
	_build_tilemap_zones(world)
	_build_facades(world)
	_build_boundaries(world)
	_build_house(world)
	_build_stele(world)
	_build_bamboo_gate(world)
	_build_stream_collision(world)
	_build_trees(world)
	_build_props(world)
	_build_interactables(world)

func _add_collision(parent: Node, pos: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = pos
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	shape.shape = rect
	body.add_child(shape)
	parent.add_child(body)

func _rect_poly(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)])

func _prop(parent: Node, pos: Vector2, polygons: Array, collision_size := Vector2.ZERO, label_text := "") -> Node2D:
	var node := Node2D.new()
	node.position = pos
	# 正式底图已包含建筑/树木外观，这里只保留标签与碰撞
	pass
	if label_text != "":
		var label := Label.new()
		label.text = label_text
		label.position = Vector2(-60, -118)
		label.size = Vector2(120, 28)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 20)
		node.add_child(label)
	parent.add_child(node)
	if collision_size != Vector2.ZERO:
		_add_collision(parent, pos + Vector2(0, -6), collision_size)
	return node

func _build_boundaries(world: Node) -> void:
	_add_collision(world, Vector2(0, -556), Vector2(1664, 32))
	_add_collision(world, Vector2(0, 556), Vector2(1664, 32))
	_add_collision(world, Vector2(-816, 0), Vector2(32, 1144))
	_add_collision(world, Vector2(816, 0), Vector2(32, 1144))

func _build_house(world: Node) -> void:
	_prop(world, Vector2(-520, -60), [
		[_rect_poly(-150, -120, 300, 120), Color("#d8c7a3")],
		[PackedVector2Array([Vector2(-175, -120), Vector2(0, -205), Vector2(175, -120)]), Color("#7a4a32")],
		[_rect_poly(-28, -78, 56, 78), Color("#5b3a29")],
		[_rect_poly(-118, -92, 52, 44), Color("#8fb8c9")],
		[_rect_poly(66, -92, 52, 44), Color("#8fb8c9")],
	], Vector2(300, 36))
	var patch := Polygon2D.new()
	patch.name = "RoofPatch"
	patch.polygon = _rect_poly(30, -196, 44, 26)
	patch.color = Color(0, 0, 0, 0)
	patch.position = Vector2(-520, -60)
	patch.add_to_group("roof_patch")
	world.add_child(patch)

func _build_stele(world: Node) -> void:
	_prop(world, Vector2(0, -430), [
		[_rect_poly(-34, -170, 68, 170), Color("#6f6a63")],
		[_rect_poly(-44, -186, 88, 22), Color("#5d5952")],
		[PackedVector2Array([Vector2(-6, -150), Vector2(4, -104), Vector2(-4, -58), Vector2(6, -14)]), Color("#b9f2df")],
	], Vector2(96, 30))

func _bamboo(world: Node, pos: Vector2) -> void:
	var polys: Array = []
	for j in range(3):
		var x := -18 + j * 18
		polys.append([_rect_poly(x, -150 - j * 14, 9, 150 + j * 14), Color("#2e7d5b")])
		polys.append([PackedVector2Array([Vector2(x - 22, -138 - j * 14), Vector2(x + 30, -150 - j * 14), Vector2(x + 4, -112 - j * 14)]), Color("#57a773")])
	_prop(world, pos, polys)

func _build_bamboo_gate(world: Node) -> void:
	for i in range(21):
		var x := -760 + i * 76
		if abs(x) < 90:
			continue
		_bamboo(world, Vector2(x, 470))
	_add_collision(world, Vector2(-445, 462), Vector2(710, 40))
	_add_collision(world, Vector2(445, 462), Vector2(710, 40))
	_prop(world, Vector2(-72, 470), [[_rect_poly(-8, -110, 16, 110), Color("#6b4a2f")]], Vector2(24, 24))
	_prop(world, Vector2(72, 470), [[_rect_poly(-8, -110, 16, 110), Color("#6b4a2f")]], Vector2(24, 24))
	_prop(world, Vector2(0, 392), [[_rect_poly(-86, -26, 172, 34), Color("#8a6a48")]], Vector2.ZERO, "谷口竹林")

func _build_stream_collision(world: Node) -> void:
	# Stream blocks movement except at the stone bridge (y 46..122)
	_add_collision(world, Vector2(282, -247), Vector2(84, 586))
	_add_collision(world, Vector2(282, 331), Vector2(84, 418))

func _build_trees(world: Node) -> void:
	var spots := [
		Vector2(-680, -360), Vector2(-300, -380), Vector2(520, -420), Vector2(700, -360),
		Vector2(-700, 220), Vector2(-120, 300), Vector2(520, 240), Vector2(700, 120),
		Vector2(120, -300), Vector2(-680, -40),
	]
	for pos in spots:
		_prop(world, pos, [
			[_rect_poly(-7, -44, 14, 44), Color("#6b4a2f")],
			[PackedVector2Array([Vector2(-46, -40), Vector2(0, -128), Vector2(46, -40)]), Color("#2f7d4f")],
			[PackedVector2Array([Vector2(-34, -84), Vector2(0, -152), Vector2(34, -84)]), Color("#3c9459")],
		], Vector2(30, 20))

func _build_props(world: Node) -> void:
	for row in range(4):
		for col in range(6):
			var pos := Vector2(470 + col * 46, -228 + row * 54)
			_prop(world, pos, [
				[PackedVector2Array([Vector2(-14, 8), Vector2(-6, -18), Vector2(0, 2), Vector2(8, -22), Vector2(14, 8)]), Color("#2f7d4f")],
			])
	_prop(world, Vector2(356, -140), [
		[_rect_poly(-6, -70, 12, 70), Color("#6b4a2f")],
		[PackedVector2Array([Vector2(0, -118), Vector2(38, -80), Vector2(0, -42), Vector2(-38, -80)]), Color("#a67c52")],
	], Vector2(40, 24))
	for i in range(4):
		_prop(world, Vector2(418, -250 + i * 58), [[_rect_poly(-26, -26, 52, 10), Color("#8a6a48")]], Vector2(52, 14))

func _interactable(world: Node, pos: Vector2, display_name: String, options: Dictionary, visual: Array) -> void:
	var area := Area2D.new()
	area.set_script(InteractableScript)
	area.position = pos
	area.display_name = display_name
	area.prompt = "E · " + display_name
	for key in options:
		area.set(key, options[key])
	pass # 外观由底图承担
	var label := Label.new()
	label.text = display_name
	label.position = Vector2(-60, -86)
	label.size = Vector2(120, 24)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 16)
	area.add_child(label)
	world.add_child(area)

func _build_interactables(world: Node) -> void:
	_interactable(world, Vector2(-520, 16), "破屋", {"action": "house"}, [])
	_interactable(world, Vector2(-640, 60), "床铺（睡觉）", {"action": "sleep"}, [
		[_rect_poly(-44, -16, 88, 30), Color("#b5654d")],
		[_rect_poly(-44, -16, 26, 30), Color("#e8dcc3")],
	])
	_interactable(world, Vector2(-380, 30), "灶台", {"action": "cook"}, [
		[_rect_poly(-30, -34, 60, 40), Color("#8a847c")],
		[PackedVector2Array([Vector2(-10, -34), Vector2(0, -56), Vector2(10, -34)]), Color("#e07840")],
	])
	_interactable(world, Vector2(-260, 150), "篝火", {"action": "campfire"}, [
		[_rect_poly(-26, -6, 52, 10), Color("#6b4a2f")],
		[PackedVector2Array([Vector2(-14, -6), Vector2(0, -48), Vector2(14, -6)]), Color("#f09a3e")],
		[PackedVector2Array([Vector2(-7, -6), Vector2(0, -30), Vector2(7, -6)]), Color("#ffd97a")],
	])
	_interactable(world, Vector2(-180, 190), "木材堆", {"action": "wood_gather"}, [
		[_rect_poly(-36, -18, 72, 24), Color("#7a5230")],
		[_rect_poly(-30, -34, 60, 18), Color("#8a6238")],
	])
	_interactable(world, Vector2(-90, 210), "石料堆", {"action": "stone_gather"}, [
		[PackedVector2Array([Vector2(-34, 8), Vector2(-18, -24), Vector2(14, -28), Vector2(34, 8)]), Color("#9b958c")],
	])
	_interactable(world, Vector2(580, -30), "药田", {"dialogue_id": "HERB_HINT"}, [])
	_interactable(world, Vector2(470, -228), "野草药", {"item_id": "wild_herb", "item_amount": 3, "one_shot": true}, [])
	_interactable(world, Vector2(214, 84), "溪流钓鱼点", {"action": "fish"}, [
		[_rect_poly(-4, -52, 6, 52), Color("#6b4a2f")],
	])
	_interactable(world, Vector2(356, -96), "水车", {"action": "waterwheel"}, [])
	_interactable(world, Vector2(-300, 430), "竹林", {"action": "bamboo"}, [])
	_interactable(world, Vector2(0, 470), "谷口", {"action": "gate"}, [])
	_interactable(world, Vector2(0, -386), "镇灵碑", {"dialogue_id": "STELE_HINT"}, [])
	_interactable(world, Vector2(480, -40), "阿棠", {"action": "atang"}, [])
	_interactable(world, Vector2(214, -60), "溪边取水", {"action": "water"}, [
		[_rect_poly(-16, -20, 32, 26), Color("#8a6a48")],
	])
	_interactable(world, Vector2(-120, -160), "野菜丛", {"action": "vegetable"}, [
		[PackedVector2Array([Vector2(-20, 8), Vector2(-8, -24), Vector2(0, 0), Vector2(10, -28), Vector2(20, 8)]), Color("#4da35a")],
	])
	_interactable(world, Vector2(120, 260), "野菜丛", {"action": "vegetable"}, [
		[PackedVector2Array([Vector2(-20, 8), Vector2(-8, -24), Vector2(0, 0), Vector2(10, -28), Vector2(20, 8)]), Color("#4da35a")],
	])
	_interactable(world, Vector2(-180, 430), "砍竹子", {"action": "bamboo_chop"}, [])
