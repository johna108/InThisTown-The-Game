extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	game.begin()
	game.player.set_process_unhandled_input(false)
	for step in [0,55,12,4]:
		for tick in step*60:
			game._process(1./60.)
			game.update_story(1./60.)
		if step==12: game.player.position.z = 5
		if step==4: game.player.position.z = -27
		for i in 8: await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png("res://.godot/render%d.png"%step)
		img.resize(800,450)
		img.save_png("res://.godot/check%d.png"%step)
	quit()
