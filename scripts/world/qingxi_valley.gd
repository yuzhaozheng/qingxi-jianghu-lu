extends Node2D
## Placeholder Qingxi Valley drawn with simple shapes.
## Replace _draw() blocks with TileMapLayer + sprites during the art milestone.
## Layout intent: broken house west, stream centre, herb field east,
## bamboo gate south, spirit-stele platform north.

const WORLD_RECT := Rect2(-640, -420, 1280, 840)

func _ready() -> void:
	queue_redraw()

func _draw() -> void:
	# Ground and paths
	draw_rect(WORLD_RECT, Color("#6fae62"))
	draw_rect(Rect2(-640, 40, 1280, 72), Color("#c9b083"))
	draw_rect(Rect2(-36, -420, 72, 840), Color("#c9b083"))
	# Stream
	draw_rect(Rect2(150, -420, 54, 840), Color("#62b6c9"))
	draw_rect(Rect2(162, -420, 8, 840), Color("#a8e3ef"))
	# Broken house placeholder
	draw_rect(Rect2(-470, -210, 220, 150), Color("#d8c7a3"))
	draw_colored_polygon(PackedVector2Array([Vector2(-500, -210), Vector2(-360, -300), Vector2(-220, -210)]), Color("#7a4a32"))
	draw_rect(Rect2(-390, -130, 52, 70), Color("#5b3a29"))
	# Herb field
	for row in range(4):
		for col in range(6):
			var pos := Vector2(300 + col * 42, -180 + row * 42)
			draw_circle(pos, 13, Color("#2f7d4f"))
			draw_circle(pos + Vector2(0, -8), 7, Color("#8fd18b"))
	# Bamboo gate / valley entrance
	for i in range(9):
		var x := -220 + i * 42
		draw_rect(Rect2(x, 300, 12, 110), Color("#2e7d5b"))
		draw_circle(Vector2(x + 6, 292), 24, Color("#57a773"))
	# Spirit stele platform
	draw_rect(Rect2(-130, -390, 260, 54), Color("#9b958c"))
	draw_rect(Rect2(-28, -390, 56, 120), Color("#6f6a63"))
	draw_circle(Vector2(0, -330), 18, Color("#b9f2df"))
	# Labels are scene nodes in main.tscn so they remain editable in the editor.
