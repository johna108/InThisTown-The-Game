extends SceneTree
var game
var p
var valid := true
func _initialize() -> void:
	run.call_deferred()

func walk(target:Vector3) -> bool:
	for i in 210:
		var diff:Vector3 = target-p.position
		diff.y = 0.
		if diff.length()<.09: return true
		var v := diff.normalized()*5.2
		p.velocity.x = v.x
		p.velocity.z = v.z
		await physics_frame
	for i in p.get_slide_collision_count():
		print(p.get_slide_collision(i).get_collider().global_transform)
	push_error("Blocked from %s toward %s"%[p.position,target])
	return false

func shot(id:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.save_png("res://.godot/"+id+".png")
	img.resize(800,450)
	img.save_png("res://.godot/check"+id+".png")

func run() -> void:
	game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	game.begin()
	p = game.player
	p.set_process_unhandled_input(false)
	for d in game.entrances:
		var base:Transform3D = d.base
		var x:float = d.offset
		var name := "store" if d.shop else "lounge"
		valid = valid and is_equal_approx(d.hinge.position.x,x-.945)
		valid = valid and d.hinge.get_child(0).position.length()<.001
		var start := base*Vector3(x,0,4.35)
		p.velocity = Vector3.ZERO
		p.position = start
		p.pivot.rotation.y = base.basis.get_euler().y
		p.model.rotation.y = p.pivot.rotation.y
		p.reset_physics_interpolation()
		for i in 10: await physics_frame
		var entered := await walk(base*Vector3(x,0,-2.55))
		p.pivot.rotation.y += .46 if d.shop else .40
		for i in 25: await physics_frame
		await shot(name)
		var inside := await walk(base*Vector3(x,0,-5.13))
		p.pivot.rotation.y = base.basis.get_euler().y+(-2.62 if d.shop else PI)
		for i in 12: await physics_frame
		await shot(name+"back")
		for i in 24: await physics_frame
		var closed:bool = absf(d.hinge.rotation.y)<.01
		var exited := await walk(start)
		print(name," entry, inside, closed, exit: ",[entered,inside,closed,exited])
		valid = valid and entered and inside and closed and exited
	game.begin()
	for i in 1400: await physics_frame
	for actor in game.residents:
		valid = valid and actor.done
		print("Resident indoors: ",actor.done, " ",actor.position)
	game.begin()
	for actor in game.residents: valid = valid and not actor.done
	quit(0 if valid else 1)
