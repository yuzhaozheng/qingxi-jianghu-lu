extends SceneTree
## Capture the main scene for visual checks:
## godot --path . --script res://tools/capture_screenshot.gd -- /tmp/qingxi.png

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var output_path := args[0] if not args.is_empty() else "/tmp/qingxi-jianghu-lu.png"
	var scene: PackedScene = load("res://scenes/main.tscn")
	var instance := scene.instantiate()
	root.add_child(instance)
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png(output_path)
	if error != OK:
		push_error("Failed to save screenshot: %s" % error)
		quit(1)
		return
	print("Screenshot saved: ", output_path)
	quit()
