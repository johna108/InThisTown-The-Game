extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func frames(count: int) -> void:
	for i in count: await physics_frame

func run() -> void:
	var lab = load("res://scenes/GameplayLab.tscn").instantiate()
	root.add_child(lab)
	await frames(12)
	var p = lab.player
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.resize(700,394)
		DirAccess.make_dir_absolute(ProjectSettings.globalize_path('res://.godot'))
		img.save_png("res://.godot/start.png")
	var ground: bool = p.is_on_floor()
	p.queued = .14
	await frames(20)
	var jump: float = p.position.y
	await frames(50)
	var landed: bool = p.is_on_floor()
	p.position = Vector3(0,.01,-6)
	await frames(12)
	var length: float = p.arm.get_hit_length()
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_E
	lab._unhandled_key_input(key)
	await frames(40)
	var clear: bool = not p.test_move(p.global_transform,Vector3(0,0,2))
	lab._unhandled_key_input(key)
	await frames(40)
	p.position.z = -4
	lab._unhandled_key_input(key)
	await frames(40)
	clear = clear and not p.test_move(p.global_transform,Vector3(0,0,-2))
	p.reset()
	await frames(12)
	print([ground,jump,landed,length,clear,p.position])
	quit(0 if ground and jump>1 and landed and length<1.2 and clear and p.position.z==9 else 1)
