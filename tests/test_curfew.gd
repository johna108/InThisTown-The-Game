extends SceneTree
var game
var p
func _initialize() -> void:
	run.call_deferred()

func shot(which:String) -> void:
	if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(640,360)
	img.save_png("res://.godot/"+which+".png")

func walk(x:float,z:float) -> void:
	for i in 400:
		var delta := Vector2(x-p.position.x,z-p.position.z)
		if delta.length() < .11: return
		var v := delta.normalized()*6
		p.velocity.x = v.x
		p.velocity.z = v.y
		await physics_frame
	push_error("Blocked at "+str(p.position))
	quit(1)

func run() -> void:
	game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	for i in 10: await physics_frame
	p = game.player
	for i in 5: await physics_frame
	await shot("title")
	game.begin()
	for i in 5: await physics_frame
	await shot("road")
	await walk(0,0)
	await shot("choice")
	await walk(9,0)
	game.interact()
	var states := [game.state]
	for secret in [true,false]:
		game.begin()
		await walk(0,-2)
		await walk(-8.5,-2)
		await walk(-8.5,-4.4)
		p.queued = .14
		await walk(-8.5,-12)
		await walk(-6,-15)
		if secret: game.interact()
		await walk(0,-18)
		await walk(0,-34)
		if secret:
			await walk(-3.45,-34)
			await walk(-3.45,-35.74)
			await shot("kitchen_path")
			await walk(-3.45,-34)
			await walk(0,-34)
			for i in 180: await physics_frame
			for person in game.residents:
				if not person.done:
					push_error("Resident blocked at "+str(person.position))
					quit(1)
					return
		game.interact()
		states.append(game.state)
	game.begin()
	game.update_story(91)
	states.append(game.state)
	print(states)
	quit(0 if states == [1,3,0,2] else 1)
