extends SceneTree
const Lost = preload("res://stories/lost_property/scripts/lost_property.gd")
var game:Node
var l:Lost
var ok := true

func _initialize() -> void:
	run.call_deferred()

func key(code:Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.pressed = true
	game._input(ev)

func tick(seconds:float,e:=false,f:=false) -> void:
	for i in roundi(seconds*60):
		l.step(1./60,1,e,f)

func snap(id:String) -> void:
	if DisplayServer.get_name()=="headless": return
	await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.resize(576,324)
	img.save_png("res://.godot/lost_"+id+".png")

func run() -> void:
	game = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	key(KEY_ENTER)
	key(KEY_DOWN)
	key(KEY_DOWN)
	key(KEY_ENTER)
	for lift in [true,false]:
		l = game.lost
		l.set_physics_process(false)
		if lift:
			var track := l.score.stream as AudioStreamMP3
			ok = ok and track!=null and track.loop and track.get_length()>0 and l.score.playing
			ok = ok and l.score.volume_db==-26.
			l.muted = true
			tick(.05)
			ok = ok and l.score.stream_paused
			l.muted = false
			tick(.05)
			ok = ok and not l.score.stream_paused
			for line:String in l.dialogue.TAKES:
				var starts:Array = l.dialogue.STARTS[l.dialogue.TAKES[line]]
				ok = ok and starts.size()==line.split(" ").size()
				ok = ok and starts[-1]<l.dialogue.clips[line].get_length()
				for j in range(1,starts.size()):
					ok = ok and starts[j]>starts[j-1]
			ok = ok and l.caption.text=="IN"
			ok = ok and not l.prompt.visible
			await snap("start")
		tick(1,true)
		var x := l.desk.position.x
		tick(.4)
		ok = ok and x==l.desk.position.x and x<7
		tick(2,true)
		if lift: await snap("hint")
		ok = ok and l.prompt.visible
		tick(4.5,true)
		if lift: await snap("desk")
		tick(6.5)
		for i in 72: l.step(1./60,0,false,false)
		ok = ok and l.phase==Lost.WALK and l.prompt.visible
		if lift: await snap("walk")
		tick(.25)
		ok = ok and not l.prompt.visible
		tick(3.75)
		ok = ok and l.phase==Lost.CALL
		tick(1,true)
		if lift: await snap("coat")
		tick(2,true)
		tick(10.5)
		ok = ok and l.phase==Lost.SAVE
		tick(2.65,true)
		tick(1)
		ok = ok and l.phase==Lost.SAVE and l.kid.position.x==22
		if lift: await snap("save")
		tick(2,true)
		tick(.25)
		ok = ok and l.phase==Lost.FREE
		tick(5)
		if lift: await snap("brass")
		tick(15)
		ok = ok and l.phase==Lost.CHOOSE
		if lift: await snap("choice")
		tick(.56,not lift,lift)
		tick(.7)
		ok = ok and l.phase==Lost.CHOOSE and l.progress==0
		tick(2,lift,not lift)
		tick(5)
		await snap("lift" if lift else "shut")
		tick(6)
		await snap("school" if lift else "shirts")
		ok = ok and (l.school.position.z>0 if lift else l.pupils[0].position.x>26)
		ok = ok and l.phase==Lost.KNOCK
		tick(3)
		if lift: await snap("knock")
		ok = ok and l.score.volume_db==-48.
		tick(.1,false,true)
		ok = ok and l.taps==0
		for short:bool in [true,true,false]:
			tick(.1)
			tick(.1,short,not short)
		tick(5)
		if lift: await snap("room")
		tick(12)
		ok = ok and l.score.volume_db==-17.
		ok = ok and l.phase==Lost.CLAP
		tick(.1,true)
		tick(5)
		if lift: await snap("bow")
		tick(9)
		ok = ok and l.phase==Lost.DECIDE
		if lift: await snap("decide")
		tick(2,lift,not lift)
		tick(17)
		await snap("copies" if lift else "kept")
		ok = ok and l.doubles[4].visible==lift
		print("Takes ",l.dialogue.heard.size()," overlaps ",l.dialogue.overlap)
		ok = ok and l.dialogue.overlap==0 and l.dialogue.heard.size()==(27 if lift else 28)
		ok = ok and l.phase==Lost.END and (l.office.position.z>0)==lift
		if lift: key(KEY_ENTER)
	key(KEY_R)
	l = game.lost
	l.set_physics_process(false)
	var peak := 0.
	for i in 10000:
		var pull := l.phase in [Lost.TOOTH,Lost.CALL,Lost.SAVE,Lost.CHOOSE,Lost.CLAP] and l.released
		if l.phase==Lost.KNOCK: pull = l.released and l.taps<2
		var second := l.released and (l.phase==Lost.DECIDE or (l.phase==Lost.KNOCK and l.taps==2))
		if l.phase==Lost.SAVE and l.kid.position.x<20.42: pull = false
		l.step(1./60,1,pull,second)
		if l.speaker.text=="KIT": peak = maxf(peak,l.lips)
		if l.phase==Lost.END: break
	print("Fast path ",l.phase," cues ",l.dialogue.heard.size()," overlaps ",l.dialogue.overlap," lip peak ",peak)
	ok = ok and l.phase==Lost.END and l.dialogue.heard.size()==28 and l.dialogue.overlap==0 and peak>.45
	key(KEY_ESCAPE)
	ok = ok and game.state==-2 and game.menu.visible and game.archive.get_section_keys("lost").size()==2
	game.queue_free()
	await process_frame
	await process_frame
	print("Lost Property - stop, retry, rescue, shutter, endings, replay, menu ",ok)
	quit(0 if ok else 1)
