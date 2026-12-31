extends SceneTree
var game
var d
var ok := true:
	set(value):
		if ok and not value: print("First failure ",get_stack())
		ok = value
func _initialize() -> void:
	run.call_deferred()
func key(code:Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	game._input(ev)
func snap() -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var id:String = d.current+str(d.index)
	if d.shot==d.SHOTS.supper: id = d.final_take
	img.save_png("res://.godot/"+id+".png")
	img.resize(560,315)
	img.save_png("res://.godot/check"+id+".png")
func solve() -> void:
	var panel = d.signal_game
	if panel.tuning:
		for target in [.66,.29]:
			panel.age = acos(1.-2.*target)/2.25
			key(KEY_E)
	else:
		key(KEY_E)
		d._process(.5)
		key(KEY_E)
		d._process(1.42)
		key(KEY_E)
	d._process(.8)

func through() -> void:
	var start:float = game.left
	while d.active:
		if d.signal_game.visible:
			d._process(.28)
			await snap()
			solve()
			ok = ok and not d.signal_game.visible
			if d.signal_game.visible: return
			continue
		if not d.spoken.is_empty():
			ok = ok and d.spoken_text.split(" ").size()==d.timings[d.spoken].size()
		if d.choosing:
			d._process(.02)
			d._process(.25)
			ok = ok and d.reply.visible
			await snap()
			key(KEY_1)
			ok = ok and d.asked and not d.reply.visible
			if d.signal_game.visible: continue
		if DisplayServer.get_name()=="headless":
			# Let each shot reach its natural transition, including the replay handoff.
			var step:int = d.index
			var scene:String = d.current
			for frame in ceili((d.duration+1.)*60.):
				if not d.active or d.choosing or d.index!=step or d.current!=scene: break
				if d.shot==d.SHOTS.supper:
					ok = ok and d.room.visible and not game.card.visible and d.spoken=="voice_"+d.final_take
				d._process(1./60.)
			if d.active and not d.choosing and d.index==step and d.current==scene:
				push_error("Stalled shot %s %d"%[scene,step])
				ok = false
				return
			continue
		if d.shot==d.SHOTS.supper:
			ok = ok and d.room.visible and not game.card.visible and d.spoken=="voice_"+d.final_take
			d.elapsed = d.files[d.spoken].get_length()*.8
			d.voice_time = d.elapsed
			d._process(.01)
		elif d.current=="relay" and d.index==4:
			d.elapsed = d.duration-.15
			d._process(.01)
		else: d.elapsed = .6
		await snap()
		ok = ok and game.left==start and d.cam.current
		key(KEY_E)
func run() -> void:
	game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	d = game.director
	ok = game.menu.page=="home" and game.menu.buttons.filter(func(b:Button) -> bool: return b.visible).size()==3
	key(KEY_DOWN)
	key(KEY_ENTER)
	ok = ok and game.menu.page=="options"
	key(KEY_ENTER)
	ok = ok and game.sound.muted
	key(KEY_ENTER)
	key(KEY_ESCAPE)
	key(KEY_UP)
	key(KEY_ENTER)
	ok = ok and game.menu.page=="stories"
	key(KEY_ENTER)
	ok = ok and d.current=="opening" and d.score.playing and d.score.stream.loop
	ok = ok and d.takes.size()==37
	for sfx_key:String in d.SFX_FILES:
		ok = ok and d.files.has(sfx_key) and d.files[sfx_key]!=null and d.files[sfx_key].get_length()>0.
	d.play_fx("sfx_flash",-11.)
	ok = ok and not d.fx.playing
	for name:String in d.takes:
		var clip:String = "voice_"+name
		var entry:Dictionary = d.takes[name]
		ok = ok and d.files[clip].get_length()>entry.starts[-1] and entry.text.split(" ").size()==entry.starts.size()
	for scene:String in d.SCENES:
		if scene in d.WATCH_TAKES: continue
		for row:Array in d.SCENES[scene]:
			if row.size()==3 or row.size()==4:
				ok = ok and (row[2] in d.takes or row[2].begins_with("narrator"))
			elif row[3]!="":
				ok = ok and row[3].begins_with("[")
	for id in d.Words.STARTS:
		var times:Array = d.Words.STARTS[id]
		ok = ok and times[-1]<d.files[id].get_length()
		for j in range(1,times.size()): ok = ok and times[j]>times[j-1]
	d.update_word(.32)
	ok = ok and d.shot==d.SHOTS.hero and not d.phone.visible and d.spoken=="narrator0" and d.spoken_text.begins_with("In this town")
	for i in 10: await physics_frame
	await through()
	ok = ok and game.player.arm.get_node("Camera").current
	game.player.position = Vector3(0,.03,6)
	for i in 12: await physics_frame
	ok = ok and d.current=="barrier"
	await through()
	ok = ok and game.call_pending and not d.active
	game.player.position = Vector3(0,.03,.5)
	for i in 12: await physics_frame
	ok = ok and d.current=="trace"
	await through()
	ok = ok and game.traced
	game.player.position = Vector3(-6,0,-14.5)
	for i in 12: await physics_frame
	ok = ok and game.action.visible
	key(KEY_E)
	ok = ok and d.current=="relay" and not d.signal_game.visible and d.index==1
	await through()
	for ending in [3,0,1,2]:
		if ending!=3:
			game.begin(true)
			key(KEY_SPACE)
		game.player.position = Vector3(0,.02,-34)
		if ending==3:
			game._physics_process(.01)
			ok = ok and d.current=="race"
			await through()
		match ending:
			3: key(KEY_E)
			0:
				game.tape = true
				key(KEY_F)
			1:
				game.player.position = Vector3(9,0,0)
				key(KEY_E)
			2: game.update_story(91)
		if ending==1:
			ok = ok and d.current=="shelter"
			key(KEY_E)
			key(KEY_E)
			key(KEY_1)
		ok = ok and d.current=="end"+str(ending)
		await through()
		if ending==3:
			ok = ok and game.invited and game.state==-1 and game.nearby()==""
			game.player.position = Vector3(-3.45,.03,-35)
			key(KEY_E)
			ok = ok and d.current=="entry"
			d.elapsed = 2.64
			d._process(.01)
			await snap()
			key(KEY_E)
			await through()
		ok = ok and game.state==ending and game.card.visible
		ok = ok and d.final_take==["both","blanket","chair","home"][ending] and not d.room.visible
	key(KEY_ENTER)
	key(KEY_R)
	key(KEY_SPACE)
	ok = ok and not d.active and game.player.is_physics_processing() and game.left==90
	game.begin(true)
	for j in d.SCENES.opening.size():
		if d.signal_game.visible: solve()
		else: d._process(d.duration+.01)
	ok = ok and not d.active and game.left==90
	game.finish(3)
	for i in 3: key(KEY_E)
	d._process(6.)
	ok = ok and d.signaling() and d.signal_game.count==0 and not game.kitchen.visible
	key(KEY_E)
	d._process(.35)
	key(KEY_E)
	d._process(.25)
	key(KEY_E)
	ok = ok and d.faults==1 and d.signal_game.count==0
	d._process(.6)
	solve()
	d._process(.32)
	ok = ok and d.index==4 and game.kitchen.visible
	key(KEY_SPACE)
	game.begin(true)
	key(KEY_SPACE)
	d.start("barrier")
	key(KEY_E)
	key(KEY_2)
	ok = ok and d.VALE[2].begins_with(d.line.text) and d.spoken_text==d.VALE[2]
	key(KEY_SPACE)
	game.dialogue.enter("route")
	game.dialogue.enter("")
	d.start("barrier")
	key(KEY_E)
	key(KEY_1)
	ok = ok and d.index==3 and d.spoken=="voice_shawsafe"
	key(KEY_SPACE)
	d.start("trace")
	for i in 3: key(KEY_E)
	key(KEY_2)
	ok = ok and not d.active and not game.traced
	d.start("relay")
	key(KEY_E)
	ok = ok and d.signal_game.recovery>0.
	d._process(.6)
	solve()
	for i in 4: key(KEY_E)
	key(KEY_2)
	ok = ok and d.live_feed and d.index==5
	key(KEY_SPACE)
	game.finish(3)
	key(KEY_SPACE)
	ok = ok and d.active and d.index==0
	for i in 3: key(KEY_E)
	for miss in 2:
		key(KEY_E)
		d._process(1.1)
		d._process(.6)
	ok = ok and d.signaling() and d.faults==2
	solve()
	key(KEY_SPACE)
	game.player.position = Vector3(-3.45,.03,-35)
	key(KEY_E)
	key(KEY_E)
	ok = ok and d.active and d.spoken=="voice_quiet"
	await through()
	ok = ok and game.state==3 and game.card.visible
	game.begin(true)
	key(KEY_SPACE)
	game.player.position = Vector3(9,0,0)
	key(KEY_E)
	key(KEY_E)
	key(KEY_E)
	key(KEY_2)
	ok = ok and game.state==-1 and not d.active and game.player.is_physics_processing()
	game.finish(3)
	for i in 3: key(KEY_E)
	for miss in 2:
		key(KEY_E)
		d._process(1.1)
		d._process(.6)
	ok = ok and d.current=="end0" and game.state==0 and not d.signal_game.visible
	key(KEY_SPACE)
	game.begin(true)
	key(KEY_SPACE)
	key(KEY_R)
	ok = ok and d.score.playing and d.current=="opening" and not d.live_feed
	key(KEY_SPACE)
	key(KEY_ESCAPE)
	ok = ok and not d.score.playing
	for choice in [KEY_1,KEY_2]:
		key(KEY_RIGHT)
		key(KEY_ENTER)
		ok = ok and d.current=="watch" and d.score.playing and d.spoken=="narrator10"
		ok = ok and d.files["mom4"]!=d.files["voice_mom4"]
		d.update_word(.42)
		ok = ok and d.line.text=="FIRST"
		for i in 4: key(KEY_E)
		d._process(.02)
		d._process(.25)
		ok = ok and d.reply.visible
		await snap()
		key(choice)
		ok = ok and d.current==("hold" if choice==KEY_1 else "turn")
		await through()
		ok = ok and game.state==4
		key(KEY_ESCAPE)
	ok = ok and game.archive.get_section_keys("watch").size()==2
	game.toggle_audio()
	d.play_fx("sfx_flash",-11.)
	ok = ok and game.sound.muted and not d.fx.playing and not d.fx2.playing
	game.toggle_audio()
	ok = ok and not game.sound.muted
	game.queue_free()
	# Fixed-FPS runs can finish before the mixer releases stopped music streams.
	OS.delay_msec(250)
	for i in 5: await process_frame
	print("Story, camera return, clock, choices and endings ",ok)
	quit(0 if ok else 1)
