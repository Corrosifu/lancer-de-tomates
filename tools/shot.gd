extends SceneTree
# Usage : bash tools/shot.sh sortie.png [secondes] [res://scene.tscn]

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var scene: String = args[2] if args.size() > 2 else ProjectSettings.get_setting("application/run/main_scene")
	change_scene_to_file(scene)
	await create_timer(float(args[1]) if args.size() > 1 else 1.0).timeout
	await RenderingServer.frame_post_draw
	var err := root.get_texture().get_image().save_png(args[0])
	print("SHOT_OK" if err == OK else "SHOT_FAIL")
	quit(0 if err == OK else 1)
