extends SceneTree
const J = preload("res://stories/thursday_jars/scripts/jars.gd")
var g:Node
var j:J
var ok := true:
	set(value):
		if ok and not value: print("First failing check ",get_stack())
		ok = value
func _initialize() -> void:
	run.call_deferred()
func tick(seconds:float,a:=0.,e:=false) -> void:
	for i in roundi(seconds*20): j.step(.05,a,e)
func key(k:Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = k
	ev.pressed = true
	g._input(ev)
func watch() -> void:
	if j.scene_id.is_empty(): return
	var before := j.t
	for i in 420:
		if j.scene_id.is_empty(): break
		j.step(.05,0,false)
	ok = ok and j.scene_id.is_empty() and j.t==before

func walk(p:float) -> void:
	for i in 250:
		watch()
		if absf(j.x-p)<.2:
			j.step(.01,0,false)
			watch()
			return
		j.step(.05,signf(p-j.x),false)
	ok = false
func snap(id:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	if id not in ["choice","hold"]: img.resize(480,270)
	img.save_png("res://.godot/jar"+id+".png")
var frame_number := 0

func tour(seconds:float,axis:=0.) -> void:
	if "--tour" in OS.get_cmdline_user_args(): await capture_frames(seconds,axis,false)

func preview(seconds:float,axis:=0.,hold:=false) -> void:
	if "--preview" in OS.get_cmdline_user_args(): await capture_frames(seconds,axis,hold)

func capture_frames(seconds:float,axis:float,hold:bool) -> void:
	for i in roundi(seconds*20):
		j.step(.05,axis,hold)
		await RenderingServer.frame_post_draw
		var capture := root.get_texture().get_image()
		capture.save_jpg("res://.godot/jars-preview/%04d.jpg"%frame_number,.93)
		frame_number+=1

func run() -> void:
	if "--preview" in OS.get_cmdline_user_args() or "--tour" in OS.get_cmdline_user_args():
		DirAccess.make_dir_recursive_absolute("res://.godot/jars-preview")
	g = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(g)
	key(KEY_ENTER)
	for i in 3: key(KEY_DOWN)
	key(KEY_ENTER)
	for attempt in 4:
		var route := mini(2,attempt)
		j = g.jars
		j.set_physics_process(false)
		ok = ok and j.score.playing and j.score.stream is AudioStreamMP3 and j.score.stream.loop
		key(KEY_M)
		ok = ok and j.score.stream_paused==g.sound.muted
		key(KEY_M)
		ok = ok and j.score.stream_paused==g.sound.muted
		if route==0:
			tick(4)
			ok = ok and not j.line.text.is_empty() and j.actions.is_empty()
			await snap("open")
			for i in 400:
				if j.phase!=J.OPEN: break
				tick(.05)
			ok = ok and j.scene_id=="quarter" and j.actions.is_empty()
			key(KEY_F)
			tick(.25,0,true)
			ok = ok and j.scene_id=="quarter" and not j.full and j.actions.is_empty()
			if "--preview" in OS.get_cmdline_user_args():
				await preview(15.8)
				await preview(1.25)
			else:
				tick(2.)
				await snap("take")
				tick(2.)
				await snap("angry")
				tick(3.)
				await snap("mom")
				watch()
				tick(.1)
			ok = ok and j.phase==J.TOAST and j.actions.size()==2
			await snap("choice")
			key(KEY_E)
			tick(.75,0,true)
			await snap("hold")
			tick(.1)
			ok = ok and j.phase==J.TOAST and j.meter==0 and not j.full
			await snap("cancel")
			key(KEY_F)
			ok = ok and j.phase==J.PRACTICE and not j.full and j.scene_id=="pretend"
			if "--preview" in OS.get_cmdline_user_args(): await preview(7.)
			else:
				tick(2.)
				await snap("pretend")
				tick(5.)
			ok = ok and j.scene_id=="lesson"
			if "--preview" in OS.get_cmdline_user_args():
				await preview(3.4)
			else: tick(3.4)
			await snap("lesson")
			await preview(1.55)
			watch()
			if "--preview" in OS.get_cmdline_user_args():
				await preview(1.65,0.,true)
				await preview(1.6)
				await preview(5.25)
				ok = ok and j.phase==J.DAY
				watch()
			if not "--preview" in OS.get_cmdline_user_args():
				tick(1,0,true)
				ok = ok and j.actions.is_empty() and j.line.text.is_empty() and j.gripping
				await snap("practice")
				tick(1.3,0,true)
				ok = ok and j.missed and j.meter==0
				tick(.8)
				tick(1.5,0,true)
				tick(1.6)
				tick(2.1)
				await snap("temper")
				watch()
			tick(.1)
			await snap("street")
			await tour(1.)
			if "--tour" in OS.get_cmdline_user_args():
				for i in 50:
					if j.offered_prank: break
					await tour(.05,1.)
				await tour(6.)
			walk(8)
			await snap("label")
			await tour(1.25)
			ok = ok and j.actions.get("E")=="Peel label"
			walk(5)
			ok = ok and j.actions.is_empty() and j.line.text.is_empty() and j.title.text.is_empty()
			await snap("walk")
			walk(8)
			key(KEY_E)
			await tour(2.8)
			walk(13)
			await snap("bakery")
			await tour(1.)
			key(KEY_E)
			await tour(3.)
			watch()
			key(KEY_F)
			await tour(6.)
			watch()
			for i in 100:
				if j.met_milo: break
				j.step(.05,1.,false)
			await tour(10.)
			if "--preview" in OS.get_cmdline_user_args(): await preview(6.95)
			else: tick(2.)
			await snap("friend")
			watch()
			walk(18)
			key(KEY_F)
			watch()
			key(KEY_F)
			ok = ok and j.hits==0
			tick(1.5)
			for i in 3:
				key(KEY_F)
				tick(1)
			ok = ok and j.trust and j.swapped and j.doorbell
		else:
			key(KEY_SPACE)
			ok = ok and j.scene_id=="quarter"
			key(KEY_SPACE)
			key(KEY_E)
			tick(1.4,0,true)
			ok = ok and j.full and j.scene_id=="bottled"
			tick(1.)
			if route==1: await snap("bottled")
			key(KEY_SPACE)
			key(KEY_SPACE)
			tick(1.5,0,true)
			tick(1.5)
		walk(27)
		ok = ok and j.market.visible and not j.street.visible and not j.kitchen.visible
		if route==0:
			tick(.28)
			await snap("mart")
			await tour(1.5)
		key(KEY_E)
		if route==0 and "--tour" in OS.get_cmdline_user_args(): await tour(6.05)
		else:
			tick(1.2)
			if route==0: await snap("vale")
			tick(5.1)
		ok = ok and j.scene_id=="separated"
		if route==0:
			if "--tour" in OS.get_cmdline_user_args(): await tour(7.)
			else: tick(1.5)
			await snap("meet")
		for i in 150:
			if j.phase!=J.PASS: break
			tick(.05)
		if route==0:
			tick(j.voice.stream.get_length()*.56)
			await snap("night")
			for i in 300:
				if j.phase!=J.NIGHT: break
				tick(.1)
		else: key(KEY_SPACE)
		if route==0:
			if "--tour" in OS.get_cmdline_user_args(): await tour(7.)
			else: tick(1.5)
			await snap("bellflash")
		walk(24)
		key(KEY_E)
		if route==0 and "--preview" in OS.get_cmdline_user_args(): await preview(4.95)
		else: tick(3.4)
		if route==0: await snap("refusal")
		walk(20)
		key(KEY_E)
		if route==0 and "--preview" in OS.get_cmdline_user_args(): await preview(4.95)
		else: tick(1.8)
		if route==0: await snap("drain")
		watch()
		if route==0:
			key(KEY_F)
			walk(1)
			ok = ok and j.kitchen.visible and j.tool.visible
			await snap("drawer")
			key(KEY_E)
			walk(8)
			key(KEY_F)
			ok = ok and j.wrench and j.marble_found
		else:
			if attempt==3:
				for i in 200:
					if j.warned: break
					j.step(.05,1.,false)
				ok = ok and j.warned
			walk(13)
			key(KEY_E)
		walk(27)
		key(KEY_E)
		watch()
		key(KEY_F)
		walk(30)
		ok = ok and j.hose.is_visible_in_tree() and not j.market.visible
		if route==0:
			tick(.28)
			await snap("bay")
			await tour(1.2)
		tick(6.5,0,true)
		if route==0:
			tick(j.voice.stream.get_length()*.35)
			await snap("march")
			for i in 300:
				if j.phase!=J.MARCH: break
				tick(.1)
			tick(4.1)
			if "--preview" in OS.get_cmdline_user_args(): await preview(4.95)
			else: tick(3.45)
			await snap("brace")
		else: key(KEY_SPACE)
		ok = ok and j.phase==J.RIDE and j.ledger
		watch()
		tick(4)
		ok = ok and j.t<1 and j.noise<.2
		if route==0: await snap("ride")
		for i in 1700:
			if j.phase!=J.RIDE: break
			if j.spill and j.scene_id.is_empty():
				if j.spill_time<.05: key(KEY_F)
				if route==0 and j.spill_time>.45 and j.spill_time<.51: await snap("spill")
				if route==0 and j.spill_time>1.45: key(KEY_F)
			var hold := fmod(j.t,7.5)<5.4
			j.step(.05,0.,hold)
		ok = ok and j.spill_done and j.rescued==(route==0)
		tick(5.2)
		if route==0:
			tick(2.)
			await snap("horn")
			await tour(3.45)
			for i in 300:
				if j.phase!=J.HORN: break
				tick(.1)
		else: key(KEY_SPACE)
		if route==0:
			watch()
			walk(110)
			key(KEY_E)
			tick(2.)
			await snap("remember")
			watch()
			tick(4.6,0,true)
			ok = ok and j.feedback_time>0 and not j.feedback_good
			await snap("twist")
			for i in 1600:
				if j.phase!=J.TWIST: break
				j.step(.05,0.,fmod(j.t,5)<4.2)
		elif route==1:
			walk(104)
			key(KEY_F)
		elif attempt==3:
			walk(113)
			key(KEY_F)
			ok = ok and j.surrendered
		else:
			watch()
			tick(91)
			ok = ok and not j.surrendered
		print("route ",route," got ",j.route," phase ",j.phase)
		ok = ok and j.route==route
		if route==0: ok = ok and j.seal_open and j.helped
		tick(3.)
		await snap("ending"+str(route))
		watch()
		if route==0:
			walk(12)
			key(KEY_E)
			ok = ok and j.scene_id=="even"
			watch()
		tick(30,1)
		if route==1: ok = ok and j.can_ring()
		key(KEY_E)
		if route==1:
			ok = ok and j.rang and not j.can_ring()
			watch()
			key(KEY_E)
		if route==0:
			tick(2.7)
			await snap("home")
		for i in 110:
			if j.done: break
			tick(.05)
		tick(.1)
		ok = ok and j.done
		key(KEY_R)
		await process_frame
	key(KEY_ESCAPE)
	ok = ok and not g.director.score.playing
	g.queue_free()
	for i in 5: await process_frame
	print("Thursday Jars ",ok," captured ",frame_number)
	quit(0 if ok else 1)
