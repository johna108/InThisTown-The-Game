extends Node
# One shot per line. All landmarks are world coordinates; the gameplay rig stays untouched.
signal complete(id:String)
var reply := preload("res://stories/lost_property/scripts/lost_prompt.gd").new()
var answers := PackedStringArray()
var anchor := Vector3.ZERO
const NARRATOR := ["In this town, sometimes you get home before you do.","See that thing out in the bay? We call it the Bellkeeper.","It sends a copy of you to your house. Same face. Same voice.","Whoever gets let in before nine gets to stay.","That's why every family has a secret knock.","I was buying milk when Mom called. I had seven minutes.","Wait. If Mom was with me, who just called?","Mr. Vale records everything the lighthouse picks up.","That tape was recorded twelve minutes before my phone rang.","I could knock like she said. Or I could play her the tape."]
const MOM := ["Honey? Tell me you're still at the store.","Someone in your coat just knocked on our door.","Come straight home. Two knocks, then one.","Don't let it hear you say your name.","I heard you downstairs. Who's on this phone?","Two knocks, then one. Come in, sweetheart.","That's my voice. I never made that call.","I'm right behind you. Don't turn around."]
const VALE := ["Back already? I just saw you walk past with your mother.","Go left at the barricade. Jump the low board.","Same coat. Same moon on the bag. Even knew my name.","Check the relay box on your left. I left a tape inside.","You found it. Play it for your mother before nine.","","Those knocks? I heard them coming from the water.","Whatever happens, don't knock back."]
const SHOTS := {
	"kitchen":[Vector3(-6.2,1.6,-31.6),Vector3(-7.07,1.66,-35.8),34.],
	"porch":[Vector3(-6.4,1.58,-28.3),Vector3(-8.47,1.57,-35.5),39.],
	"call":[Vector3(-2.4,3.4,26.5),Vector3(-6.75,2.2,20.5),47.],
	"gate":[Vector3(3.7,1.48,-28.4),Vector3(-1,1.72,-35.6),45.],
	"hero":[Vector3(1.18,1.37,25.34),Vector3(0,1.43,28),33.],
	"window":[Vector3(2.6,2.7,28.1),Vector3(10.84,4.53,22.22),23.],
	"woman":[Vector3(5.12,1.42,2.01),Vector3(8.81,1.34,.13),32.],
	"road":[Vector3(-1.26,2.33,1.47),Vector3(-7.71,1.1,-6),40.],
	"box":[Vector3(-5.26,1.29,-13.62),Vector3(-6,.99,-15.63),32.],
	"water":[Vector3(3.9,2.4,-36.6),Vector3(-2.5,7.9,-62),43.],
	"beam":[Vector3(-5,4,-47),Vector3(21,22,-85),27.],
	"red":[Vector3(6.5,1.62,-1.74),Vector3(10.84,1.5,0),36.],
	"blue":[Vector3(-9.04,1.52,-33.19),Vector3(-9.65,1.42,-35.93),43.],
	"double":[Vector3(1.55,1.51,-30.28),Vector3(0,1.38,-34.25),31.],
	"street":[Vector3(-1,2.9,24),Vector3(0,1.7,-11),48.]
}
const SCENES := {
	"watch":[
		["beam","LIGHTHOUSE LOG   /   8:39 PM","static","My first night alone on watch. Vale left one rule in the log.",4],
		["water","PAGE 12","knock","If the sea knocks, keep the beam on it.",3.6],
		["window","HOUSE 12   /   DISTRESS CALL","mom4"],
		["gate","SWITCHBOARD","buzz","The caller is using my extension.",3]],
	"hold":[
		["water","8:41 PM","knock","The shape in the beam stops moving.",3],
		["double","HOUSE 12","latch","Its shadow keeps walking.",3],
		["box","OUTGOING   /   RELAY 09","static","I send the recording to Vale. He signs for it twelve minutes later.",5]],
	"turn":[
		["blue","8:41 PM","latch","I swing the beam toward the house. A girl blinks in the glare.",4],
		["water","CHANNEL 12","mom7"],
		["beam","LIGHTHOUSE LOG","toll","A wet hand closes the book over mine.",4]],
	"opening":[
		["hero","MOM   /   8:53 PM","mom0"],
		["blue","MOM   /   PHONE","mom1"],
		["double","NUMBER 12","knock","[ Two quick knocks. Then one. ]",1.92],
		["hero","MOM   /   PHONE","mom2"],
		["kitchen","LEO","dad"],
		["porch","LEO","lesson"],
		["kitchen","DAD’S SIGNAL","","",1],
		["porch","","","",2.3],
		["double","LEO","narrator2"],
		["gate","LEO","narrator3"],
		["hero","MOM","mom3"]],
	"race":[
		["porch","NUMBER 12","knock","[ Two knocks. A pause. One more. ]",1.95],
		["double","MOM","mom5"],
		["porch","LEO","chain"],
		["box","MR. VALE","vale3"]],
	"shelter":[
		["woman","MRS. SHAW","shawroom","latch"],
		["red","LEO","boy"]],
	"barrier":[
		["woman","WOMAN AT THE RED DOOR","vale0"],
		["woman","WOMAN AT THE RED DOOR","vale2"],
		["road","WOMAN AT THE RED DOOR","vale1"],
		["red","MRS. SHAW","shawsafe","latch"],
		["woman","LEO","shaw"],
		["box","MR. VALE   /   VOICEMAIL","message","buzz"]],
	"relay":[
		["box","RELAY 09   /   8:41 PM","static","",3.3],
		["water","RECORDING   /   8:41 PM","mom0"],
		["blue","RECORDING   /   8:41 PM","mom2"],
		["box","YOU","narrator8"],
		["double","LEO","doubt","knock"],
		["beam","MR. VALE   /   ON TAPE","vale7"],
		["box","LEO","wire","static"],
		["kitchen","MOM   /   LIVE","mom4"],
		["double","LEO","needle","static"],
		["gate","YOU","narrator9"]],
	"end0":[
		["blue","MY SIDE OF THE DOOR","knock","[ Two quick knocks. Then one. ]",1.95],
		["porch","MOM","mom5"],
		["double","LEO","inside","knock"]],
	"end1":[
		["red","LEO","key","latch"],
		["window","MOM   /   PHONE","mom4"],
		["red","THE OTHER SIDE OF THE DOOR","mom7"]],
	"end2":[
		["beam","9:00 PM","toll","",2.7],
		["double","NUMBER 12","mom5"],
		["porch","9:00 PM","","",2.4],
		["kitchen","9:00 PM","latch","",1.8]],
	"end3":[
		["blue","TAPE   /   8:41 PM","mom2"],
		["kitchen","MOM   /   INSIDE","mom6"],
		["double","LEO","pocket","knock"],
		["kitchen","MY PHONE   /   FLASHLIGHT","","",3],
		["porch","THE KITCHEN   /   HER ANSWER","","",3],
		["kitchen","MOM","dishes"]]
}
const WATCH_TAKES := {
	"watch":["narrator10","narrator11","mom4","narrator12"],
	"hold":["narrator13","narrator14","narrator15"],
	"turn":["narrator16","mom7","narrator17"]
}
const Words = preload("res://stories/curfew/story_words.gd")
var spoken := ""
var spoken_text := ""
var voice_time := 0.
var shop_word:Label
var live_feed := false
var phone:Node3D
var source := AudioStreamPlayer3D.new()
var score := AudioStreamPlayer.new()
var cam := Camera3D.new()
var actor := preload("res://shared/scripts/resident.gd").new()
var twin := preload("res://shared/scripts/hero.gd").new()
var mother := preload("res://shared/scripts/hero.gd").new()

func dress_adult(person:Node3D,hair:String,coat:String) -> void:
	for mesh in person.chest.get_children():
		if mesh is MeshInstance3D: mesh.hide()
	for mesh in person.head.get_children():
		if mesh is MeshInstance3D and mesh.material_override in [person.paint(person.HAIR),person.paint("50291c"),person.paint("512819"),person.paint("603323"),person.paint("351a16"),person.paint("562c1e")]:
			mesh.hide()
	person.pack.hide()
	person.box(person.chest,Vector3(0,.24,0),Vector3(.68,.69,.48),.095,coat)
	person.box(person.head,Vector3(0,.232,.027),Vector3(.723,.24,.626),.1,hair)
	person.box(person.head,Vector3(0,.056,.223),Vector3(.68,.43,.22),.09,hair)
	person.oval(person.head,Vector3(.13,.37,.16),Vector3(.48,.44,.46),hair)
	for side in [-1,1]:
		person.oval(person.head,Vector3(.337*side,-.134,-.072),Vector3.ONE*.082,"ffcd65")
		person.band(person.chest,Vector3(.23*side,.52,-.232),Vector3(0,.29,-.25),.048,"fff1cd")
		if person==actor:
			var rim := TorusMesh.new()
			rim.inner_radius = .09
			rim.outer_radius = .105
			person.piece(person.head,Vector3(side*.14,-.04,-.307),rim,"552238").rotation.x = PI/2
var hud := CanvasLayer.new()
var slate:Label
var who:Label
var line:Label
var sound := AudioStreamPlayer.new()
var files := {}
var takes:Dictionary = {}
var timings:Dictionary = {}
var current := ""
var index := 0
var elapsed := 0.
var duration := 0.
var game
var active := false
var shot:Array
var saved_mouse:int
var old_surf := -19.
var crossed := false
var choosing := false
var asked := false
var witness_mouth:MeshInstance3D
var mother_mouth:MeshInstance3D
var eyelid := ColorRect.new()
var breath := 0.
var foreground:Node3D
var flashlight := OmniLight3D.new()
var signal_game := preload("res://stories/curfew/signal.gd").new()
var last_flash := -1.
var faults := 0
var reels:Array[Node3D] = []
var cassette := Node3D.new()
var lamp := OmniLight3D.new()

func build_relay() -> void:
	add_child(cassette)
	cassette.position = Vector3(-6,.83,-15.64)
	actor.box(cassette,Vector3.ZERO,Vector3(.76,.42,.11),.03,"f7cb79")
	actor.box(cassette,Vector3(0,.025,.06),Vector3(.69,.25,.02),.01,"27324a")
	for side in [-1,1]:
		var spool := actor.joint(cassette,"Spool",Vector3(side*.187,.026,.09))
		reels.append(spool)
		actor.oval(spool,Vector3.ZERO,Vector3(.105,.105,.014),"fff1cd")
		actor.oval(spool,Vector3(0,0,.016),Vector3(.052,.052,.01),"192131")
		for tooth in 3:
			var bar := actor.box(spool,Vector3(0,0,.023),Vector3(.126,.013,.007),.003,"f2b858")
			bar.rotation.z = tooth*PI/3.
	add_child(lamp)
	lamp.position = Vector3(-6,1.25,-15.02)
	lamp.light_color = Color("87ecff")
	lamp.omni_range = 1.8

func signaling() -> bool:
	return current=="end3" and index==3

func signal_hit() -> void:
	last_flash = elapsed
	flashlight.visible = not signal_game.tuning
	game.sound.click()

func signal_miss() -> void:
	if signaling():
		faults+=1
		twin.show()
		twin.position = Vector3(-7.45,.02,-34.45)
		twin.rotation.y = PI
	flashlight.hide()
	voice("buzz")
	if signaling() and faults>=2 and not live_feed:
		twin.position = Vector3(0,.02,-34.2)
		signal_game.hide()
		game.state = 0
		current = "end0"
		index = 0
		show_line()

func setup(host:Node) -> void:
	game = host
	build_relay()
	for node in host.get_children():
		if node is Node3D and node.position.distance_to(Vector3(-10.45,0,-36))<.05:
			foreground = node
	add_child(flashlight)
	flashlight.position = Vector3(-7.07,1.67,-34.74)
	flashlight.light_color = Color("b8edff")
	flashlight.omni_range = 3.4
	flashlight.light_energy = 1.45
	flashlight.hide()
	add_child(cam)
	cam.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cam.near = .055
	add_child(actor)
	dress_adult(actor,"b8acbc","36706e")
	actor.band(actor.head,Vector3(-.05,-.04,-.31),Vector3(.05,-.04,-.31),.016,"552238")
	add_child(mother)
	dress_adult(mother,"542433","ba4561")
	mother_mouth = mother.oval(mother.head,Vector3(0,-.15,-.286),Vector3(.09,.034,.014),"451c22")
	mother.position = Vector3(-9.65,.035,-34.64)
	mother.rotation.y = PI
	mother.hide()
	actor.position = Vector3(8.8,.07,.18)
	actor.rotation.y = 2.
	witness_mouth = actor.oval(actor.head,Vector3(0,-.154,-.284),Vector3(.091,.037,.014),"351c1c")
	witness_mouth.hide()
	add_child(twin)
	twin.position = Vector3(0,.02,-34.2)
	twin.rotation.y = PI
	twin.hide()
	var model:Node3D = game.player.model
	phone = actor.joint(model.arms[1],"Handset",Vector3(-.076,-.57,-.087))
	actor.box(phone,Vector3.ZERO,Vector3(.062,.34,.17),.022,"101627")
	actor.box(phone,Vector3(-.032,0,0),Vector3(.009,.285,.14),.004,"96e6db")
	actor.oval(phone,Vector3(.033,.112,-.04),Vector3(.01,.024,.024),"537080")
	phone.hide()
	add_child(source)
	source.unit_size = 7.
	source.volume_db = -12.
	add_child(score)
	const TRACK := "res://audio/inthistown_numbers.mp3"
	if ResourceLoader.exists(TRACK) or FileAccess.file_exists(TRACK):
		var track:AudioStreamMP3 = load(TRACK) if ResourceLoader.exists(TRACK) else AudioStreamMP3.load_from_file(TRACK)
		if track:
			track.loop = true
			score.stream = track
	add_child(sound)
	sound.volume_db = -4.
	for id in ["buzz","knock","static"]:
		files[id] = load("res://stories/curfew/audio/"+id+".wav")
	timings = Words.STARTS.duplicate()
	takes = JSON.parse_string(FileAccess.get_file_as_string("res://stories/curfew/audio/dialogue.json"))
	for id:String in takes:
		var clip:String = takes[id].path
		files["voice_"+id] = load(clip) if ResourceLoader.exists(clip) else AudioStreamWAV.load_from_file(clip)
		timings["voice_"+id] = takes[id].starts
	for key:String in Words.STARTS:
		var path := "res://stories/curfew/audio/"+key.replace("narrator","adam")+".wav"
		files[key] = load(path) if ResourceLoader.exists(path,"AudioStreamWAV") else AudioStreamWAV.load_from_file(path)
	files["latch"] = game.sound.latch.stream
	files["toll"] = game.sound.toll.stream
	add_child(hud)
	hud.layer = 7
	hud.add_child(eyelid)
	eyelid.size = Vector2(1280,720)
	eyelid.color = Color.BLACK
	for y in [0,594]:
		var bar := ColorRect.new()
		hud.add_child(bar)
		bar.color = Color("080f1a")
		bar.position.y = y
		bar.size = Vector2(1280,52 if y==0 else 126)
	slate = title(46,11,18,"",false)
	hud.add_child(reply)
	hud.add_child(signal_game)
	signal_game.pulse.connect(signal_hit)
	signal_game.missed.connect(signal_miss)
	signal_game.solved.connect(advance)
	who = title(0,610,17,"",true)
	line = title(0,650,25,"",true)
	shop_word = Label.new()
	game.speech.add_child(shop_word)
	shop_word.position = Vector2(175,94)
	shop_word.size = Vector2(740,60)
	shop_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for label:Label in [line,shop_word]:
		label.pivot_offset = Vector2(label.size.x*.5,24)
		label.add_theme_constant_override("outline_size",7)
		label.add_theme_color_override("font_outline_color",Color("101828"))
	hud.hide()

func title(x:int,y:int,sz:int,value:String,center:bool) -> Label:
	var label := Label.new()
	hud.add_child(label)
	label.position = Vector2(x,y)
	label.size.x = 1280-x
	label.text = value
	label.modulate = Color("ffd49a")
	label.add_theme_font_size_override("font_size",sz)
	if center: label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label

func update_word(dt:float) -> void:
	if spoken.is_empty(): return
	voice_time += dt
	var t := voice_time
	if sound.playing:
		t = maxf(0.,sound.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())
	var starts:Array = timings[spoken]
	var index_word := starts.bsearch(t,false)-1
	if not active and game.state!=-1: return
	if game.episode==0:
		var words := spoken_text.split(" ",false)
		var start := 0
		var caption := line if active else shop_word
		caption.text = ""
		if t>=files[spoken].get_length(): return
		for i in words.size():
			var tail := words.size()-i-1
			var pause := words[i].right(1) in [".","?","!",",","…"]
			if tail==0 or (tail>=2 and (i-start>=5 or pause)):
				if i>=index_word:
					caption.text = " ".join(words.slice(start,i+1))
					break
				start = i+1
		caption.add_theme_font_size_override("font_size",25)
		return
	var label := line if active else shop_word
	label.text = ""
	if index_word<0 or t>=files[spoken].get_length(): return
	label.text = spoken_text.get_slice(" ",index_word).to_upper()
	label.scale = Vector2.ONE*(1.+.12*exp(-22.*(t-float(starts[index_word]))))

func voice(key:String) -> void:
	sound.stop()
	source.stop()
	spoken = key if key in timings else ""
	voice_time = 0.
	var label := line if active else shop_word
	label.scale = Vector2.ONE
	label.modulate = Color("fff8ea") if spoken.is_empty() else Color("ffde66")
	label.add_theme_font_size_override("font_size",25 if spoken.is_empty() else 39)
	if not spoken.is_empty():
		spoken_text = takes[key.trim_prefix("voice_")].text if key.begins_with("voice_") else line.text
		update_word(0.)
	if key=="" or AudioServer.get_driver_name()=="Dummy": return
	if active and key in ["knock","latch","static"]:
		source.position = shot[0].lerp(shot[1],.65)+Vector3.RIGHT*1.8
		source.stream = files[key]
		source.play()
		source.stream_paused = game.sound.muted
		return
	sound.stream = files[key]
	sound.volume_db = -13 if key in ["static","knock","latch","toll","buzz"] else -4
	sound.volume_db = -80. if game.sound.muted else sound.volume_db
	sound.play()

func start(id:String) -> void:
	if id in ["opening","watch"] and score.stream:
		score.volume_db = -26.
		score.play()
		score.stream_paused = game.sound.muted
	slate.text = "IN THIS TOWN    /    "+("NIGHT WATCH" if id=="watch" else "THE CURFEW")
	current = id
	index = 0
	choosing = false
	asked = false
	active = true
	saved_mouse = Input.mouse_mode
	old_surf = game.sound.surf.volume_db
	game.sound.surf.volume_db = -24
	game.layer.hide()
	game.player.set_physics_process(false)
	game.player.set_process_unhandled_input(false)
	game.player.queued = 0.
	hud.show()
	cam.make_current()
	show_line()

func show_line() -> void:
	reply.dismiss()
	elapsed = 0.
	flashlight.hide()
	signal_game.hide()
	if signaling() or (current=="opening" and index==6) or (current=="relay" and index==0):
		faults = 0
		last_flash = -1.
		signal_game.begin(current=="relay",game.dialogue.clue or live_feed)
	var row:Array = SCENES[current][index]
	if current=="end3" and index==4: twin.position = Vector3(0,.02,-34.2)
	if current=="race" and index==3 and game.tape: row = ["kitchen","MOM","mom3"]
	if current=="barrier" and index==1 and asked: row = SCENES.barrier[2]
	if current=="relay" and index==7 and not live_feed:
		index = 9
		row = SCENES.relay[index]
	if live_feed and current=="end3" and index==2:
		row = ["double","LEO","plug","static"]
	shot = SHOTS[row[0]]
	game.sound.surf.volume_db = -17. if row[0]=="water" else -26.
	who.text = row[1]
	var key:String = row[2]
	if current not in WATCH_TAKES and key in takes:
		key = "voice_"+key
		line.text = takes[row[2]].text
		duration = files[key].get_length()+(.62 if row[2] in ["mom7","vale7","inside","dishes"] else .24)
	elif row.size()>3:
		line.text = row[3]
		duration = row[4]
	else:
		line.text = (NARRATOR if key.begins_with("narrator") else MOM if key.begins_with("mom") else VALE)[int(key.right(1))]
		duration = files[key].get_length()+(1.35 if key in ["mom7","mom6","narrator6","vale7"] else .65)
	if current not in WATCH_TAKES and key.begins_with("narrator"):
		duration = files[key].get_length()+.25
	if foreground: foreground.visible = row[0] not in ["blue","porch"]
	game.player.visible = row[0]=="hero"
	phone.visible = game.player.visible
	actor.visible = row[0]=="woman"
	mother.visible = current=="end3" and index==5
	if mother.visible:
		mother.position.z = -34.64
		shot = [Vector3(-8.8,1.58,-32.13),Vector3(-9.65,1.38,-34.64),34.]
	twin.visible = row[0]=="double"
	if current=="end2":
		game.lighting(1.)
		game.beacon.hide()
	eyelid.modulate.a = .65 if index==0 else .15
	frame_shot(0.)
	if game.episode==0:
		slate.text = ""
		if signal_game.visible: line.text = ""
		game.kitchen.visible = not (current=="relay" or current.begins_with("end"))
	if current in ["watch","hold","turn"] and row.size()>3:
		# Night Watch layers the original cue under Adam's read.
		var cue := key
		key = WATCH_TAKES[current][index]
		duration = maxf(duration,files[key].get_length()+.5)
		voice(key)
		if AudioServer.get_driver_name()!="Dummy":
			source.position = cam.global_position+Vector3.UP
			source.stream = files[cue]
			source.play()
			source.stream_paused = game.sound.muted
	else:
		voice(key)
		if row.size()==4 and AudioServer.get_driver_name()!="Dummy":
			source.position = cam.global_position+Vector3.UP
			source.stream = files[row[3]]
			source.stream_paused = false
			source.play()
			source.stream_paused = game.sound.muted

func frame_shot(t:float) -> void:
	var u := smoothstep(0.,1.,t)
	var focus:Vector3 = shot[1]
	var origin:Vector3 = shot[0]
	cam.fov = shot[2]
	if shot==SHOTS.porch:
		# Hold the door and the signal in the same frame.
		var flash := (elapsed>.25 and elapsed<.5) or (elapsed>.73 and elapsed<1.04) or (elapsed>1.78 and elapsed<2.22)
		if spoken=="voice_lesson":
			flash = false
			for word in [6,8,10]:
				var offset := elapsed-float(timings[spoken][word])
				if offset>=0. and offset<.24: flash = true
		game.kitchen.visible = flash and current in ["opening","end3"]
		if current=="race":
			twin.show()
			twin.position = Vector3(-9.65,.02,lerpf(-31.7,-34.8,u) if index==0 else -34.8)
			twin.rotation.y = 0.
			game.kitchen.show()
		if current=="end2":
			twin.show()
			twin.position = Vector3(-9.65,.02,-33.1-1.94*u)
			twin.rotation.y = 0.
			game.kitchen.show()
	elif shot==SHOTS.kitchen and current=="end3" and index==5:
		game.kitchen.show()
	elif shot==SHOTS.double:
		origin.x -= u*1.2
		cam.fov -= u*5.
	elif shot==SHOTS.hero or shot==SHOTS.woman:
		origin = origin.lerp(focus,u*.12)
	elif shot==SHOTS.box:
		origin.y += .6*(1.-u)
		origin = origin.lerp(focus,u*.18)
	cam.position = origin
	cam.look_at(focus)

func choose(route:bool) -> void:
	choosing = false
	asked = route
	if current=="shelter":
		stop(false)
		if route: game.finish(1)
		return
	if current=="watch":
		current = "hold" if route else "turn"
		index = 0
		show_line()
		return
	if current=="relay":
		live_feed = not route
		index = 7
		show_line()
		return
	index = 1
	show_line()

func advance() -> void:
	if signal_game.visible:
		signal_game.press()
		return
	if current=="shelter" and index==1:
		choosing = true
		line.text = ""
		anchor = shot[1]
		answers = ["1","Go inside","2","Keep running"]
		return
	if (current=="barrier" and index==0) or (current=="relay" and index==6) or (current=="watch" and index==3):
		choosing = true
		spoken = ""
		line.text = ""
		sound.stop()
		source.stop()
		match current:
			"barrier":
				cam.fov = 36.
				cam.look_at(shot[1]+Vector3.UP*.12)
				anchor = shot[1]+Vector3.UP*.78
				answers = ["1","How do I get home?","2","What did they look like?"]
			"relay":
				anchor = shot[1]+Vector3.UP*.54
				answers = ["1","Take tape","2","Listen live"]
			"watch":
				shot = SHOTS.beam
				frame_shot(0.)
				anchor = game.beacon.global_position+Vector3.UP*3.3
				answers = ["1","Hold beam on bay","2","Find caller"]
		return
	index+=1
	if current=="barrier" and index==2: index=3
	if index>=SCENES[current].size(): stop()
	else: show_line()

func stop(notify:=true) -> void:
	sound.stop()
	source.stop()
	if not active: return
	active = false
	signal_game.hide()
	flashlight.hide()
	spoken = ""
	reply.dismiss()
	choosing = false
	witness_mouth.hide()
	var finished := current
	current = ""
	if foreground: foreground.show()
	game.player.visible = true
	phone.hide()
	actor.show()
	mother.hide()
	twin.hide()
	game.beacon.show()
	game.kitchen.show()
	twin.position = Vector3(0,.02,-34.2)
	twin.rotation.y = PI
	game.sound.surf.volume_db = old_surf
	game.player.get_node("Pivot/Arm/Camera").make_current()
	hud.hide()
	game.layer.show()
	game.player.set_physics_process(game.state==-1)
	game.player.set_process_unhandled_input(game.state==-1)
	Input.mouse_mode = saved_mouse
	if notify: complete.emit(finished)

func _process(dt:float) -> void:
	var at_relay:bool = active and shot==SHOTS.box
	cassette.visible = at_relay or (game.episode==0 and not game.tape)
	lamp.visible = cassette.visible
	lamp.light_energy = 1.15 if at_relay else .58+.34*sin(Time.get_ticks_msec()*.005)
	if at_relay:
		for spool in reels: spool.rotation.z -= dt*(4. if signal_game.visible else 1.6)
		if signal_game.visible: lamp.light_energy += 2.*signal_game.count
	update_word(dt)
	var talking:bool = not spoken.is_empty() and voice_time<files[spoken].get_length()
	score.volume_db = move_toward(score.volume_db,-26. if talking else -17.,dt*25.)
	actor.animate(dt,Vector3.ZERO,true)
	if not active: return
	breath+=dt
	if mother.visible:
		mother.animate(dt,Vector3.ZERO,true)
		mother_mouth.visible = talking and sin(elapsed*24.)>-.45
		mother.head.rotation.z = .17*sin(elapsed*2.)
		for arm in mother.arms: arm.rotation.x = 1.45*smoothstep(.12,.85,elapsed)
		mother.position.z = -34.64+.54*smoothstep(.45,2.1,elapsed)
	actor.head.rotation.y += .06*sin(breath*2.)
	witness_mouth.visible = actor.visible and not choosing and talking and spoken in ["voice_vale0","voice_vale2","voice_shawroom"]
	if witness_mouth.visible:
		var peak := AudioServer.get_bus_peak_volume_left_db(0,0)
		witness_mouth.scale.y = lerpf(witness_mouth.scale.y,clampf(db_to_linear(peak)*.113,.006,.053),1.-exp(-33.*dt))
	if actor.visible:
		var gesture := smoothstep(.1,.85,elapsed)
		actor.arms[0].rotation.x += gesture*(.55 if choosing else 1.15)
		actor.head.rotation.z += .15 if choosing else -.09*gesture
		actor.brows[0].rotation.z += .32
	if choosing:
		eyelid.modulate.a = 0.
		reply.track(dt,cam,anchor,answers)
		return
	if current=="race" and index==1:
		twin.position = Vector3(0,.02,-34.2)
		twin.rotation.y = PI
	if twin.visible:
		twin.animate(dt,Vector3.FORWARD*2. if (current=="end2" and index==2) or (current=="race" and index==0) else Vector3.ZERO,true)
		twin.head.rotation.z = .26*smoothstep(.7,1.3,elapsed)
		twin.arms[1].rotation.x += 1.42*smoothstep(1.,2.,elapsed)
	if game.player.visible:
		var model:Node3D = game.player.model
		model.animate(dt,Vector3.ZERO,true)
		var pause := index==3
		var lift := 1.-smoothstep(duration-.78,duration,elapsed) if pause else smoothstep(0.,.68,elapsed)
		model.arms[1].rotation.x = 2.64*lift
		phone.rotation.x = -2.64*lift
		model.head.rotation.z += .14*lift
		model.head.rotation.y -= .43*smoothstep(.2,.7,elapsed) if pause else .08
		model.eyes[0].scale.y *= 1.2
		model.eyes[1].scale.y *= 1.2
		model.brows[1].rotation.z += .39*lift
	elapsed+=dt
	eyelid.modulate.a = maxf(.0,1.-elapsed/.38) if index==0 else 0.
	if signal_game.visible:
		flashlight.visible = not signal_game.tuning and elapsed-last_flash<.22
		game.kitchen.visible = signal_game.lit() and current=="opening"
		signal_game.tick(dt)
		return
	if index==SCENES[current].size()-1:
		eyelid.modulate.a = maxf(eyelid.modulate.a,smoothstep(duration-.31,duration,elapsed))
	frame_shot(elapsed/duration)
	if elapsed>=duration:
		if game.episode==0 and talking and sound.playing: return
		advance()

