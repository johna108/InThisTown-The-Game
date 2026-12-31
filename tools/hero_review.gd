extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("c6c9d4")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("ffe9e1")
	env.ambient_light_energy = .52
	world.environment = env
	scene.add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-42,-32,0)
	light.shadow_enabled = true
	light.light_energy = 1.25
	scene.add_child(light)
	var camera := Camera3D.new()
	scene.add_child(camera)
	camera.position = Vector3(0,1.55,6)
	camera.look_at(Vector3(0,.99,0))
	camera.fov = 22
	preload("res://shared/scripts/blocks.gd").box(scene,Vector3(0,-.1,0),Vector3(100,.2,100),"c6c9d4")
	for i in 3:
		var h = preload("res://shared/scripts/hero.gd").new()
		scene.add_child(h)
		h.position.x = (i-1)*1.39
		h.rotation.y = [2.79,.28,1.98][i]
		for k in 60:
			h.animate(1./60.,Vector3(0,0,8.5 if i==2 else 0),true)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("res://.godot/hero.png")
	img.resize(800,450)
	img.save_png("res://.godot/checkhero.png")
	quit()
