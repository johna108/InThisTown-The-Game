extends "res://stories/thursday_jars/scripts/cinema.gd"
signal finished(route:String)
enum {OPEN,TOAST,PRACTICE,DAY,GAME,PASS,NIGHT,CHASE,EMPTY,SNEAK,PEEK,MARCH,RIDE,REVEAL,HORN,PIER,TWIST,AFTER,CARD}
const LINES := ["In this town, nobody ever slams a door. Whenever you feel angry, scared, or jealous, you breathe it into glass. Mom burns dinner? Two clicks shut, and she's humming again. Kids swap labels just to watch their dads open middle school panic at breakfast.","Every Thursday night, the porches glow waiting for midnight. Then at eleven fifteen, Milo's porch had four full jars on the rail. Milo never used a jar. Not once.","At five to twelve, the driver tapped his bell once. Every front door opened. Without anger or fear left inside, nobody knew how to say no. Nobody was throwing our bad days away. He was emptying the street to load it.","He hooked the glass vat to the harbor foghorn. One breath from him would quiet the coast forever. If that lid keeps his silence inside, what happens if I open it?","Good thing you didn't bottle that.","Every porch down the block sounds so terribly loud. Good thing you brought crates.","I can't remember why I ever carried an empty jar."]
const TITLES := ["THE LOUDEST MORNING","THE THURSDAY DRIVER","TWO CLICKS SHUT"]
var phase := OPEN
var t := 0.
var clock := 0.
var x := 0.
var done := false
var second_click := 0.
var swapped := false
var peeled := false
var hits := 0
var last := -1
var wrench := false
var note := false
var lure := 0.
var safe := false
var meter := 0.
var drift := 0.
var noise := 0.
var charge := 0.
var route := -1
var rang := false
var click_stage := 0
var reaction := 0.
var hud := CanvasLayer.new()
var title := Label.new()
var line := Label.new()
var actions:Dictionary[String,String] = {}
var plate := StyleBoxFlat.new()
var key_face := StyleBoxFlat.new()

var voice := AudioStreamPlayer.new()
var fx := AudioStreamPlayer.new()
var silent := false
var reel := -1
const CueTimes = preload("res://stories/thursday_jars/scripts/narration_times.gd")
var caption_back := StyleBoxFlat.new()
var last_caption := ""
var spoken_line := ""
var spoken_since := 0.
var dialogue:Dictionary = {}
const DIALOGUE_FILE := "res://stories/thursday_jars/audio/dialogue.json"
var popped_at := 0.
var gripping := false
var lean := 0.
var host:Node
var score:AudioStreamPlayer
var missed := false
var cues := Control.new()
var progress := -1.
var cycle_time := 0.
var release_at := 0.
var spill := false
var spill_done := false
var spill_time := 0.
var spill_attempt := -1
var room_fade := 0.
var offered_prank := false
var shop_intro := false
var left_shop := false
var driver_warning := false
var moved := false
var met_milo := false
var helped := false
var seal_open := false
var played := false
var warned := false
var showed_bell := false
var feedback_good := false
var feedback_time := 0.

func flash(good:bool) -> void:
	feedback_good = good
	feedback_time = .36

func _exit_tree() -> void:
	score.stop()
	voice.stop()
	fx.stop()

func _ready() -> void:
	host = get_parent()
	if FileAccess.file_exists(DIALOGUE_FILE):
		dialogue = JSON.parse_string(FileAccess.get_file_as_string(DIALOGUE_FILE))
	build()
	dress_set()
	add_child(hud)
	hud.layer = 12
	plate.bg_color = Color("10151bec")
	plate.set_corner_radius_all(12)
	plate.shadow_color = Color("00000040")
	plate.shadow_size = 6
	plate.shadow_offset = Vector2(0,3)
	key_face.bg_color = Color("fff8e9")
	key_face.set_corner_radius_all(9)
	caption_back.set_corner_radius_all(22)
	caption_back.bg_color = Color("101828ec")
	caption_back.shadow_size = 5
	caption_back.shadow_color = Color("00000036")
	for l in [title,line]:
		hud.add_child(l)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.size = Vector2(1240,74)
		l.position = Vector2(20,60 if l==title else 595)
		l.add_theme_font_size_override("font_size",26 if l==line else 21)
		l.add_theme_constant_override("outline_size",7)
		l.add_theme_color_override("font_outline_color",Color("091627"))
		l.modulate = Color("fff6df")
	line.add_theme_stylebox_override("normal",caption_back)
	line.add_theme_constant_override("outline_size",0)
	line.add_theme_font_size_override("font_size",27)
	line.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	line.hide()
	hud.add_child(cues)
	cues.draw.connect(draw_cues)
	score = host.director.score
	score.volume_db = -26.
	score.play()
	add_child(voice)
	add_child(fx)
	fx.volume_db = -11
	mute(host.sound.muted)
	go(OPEN)
	step(.001,0,false)

func mute(value:bool) -> void:
	silent = value
	score.stream_paused = value
	voice.volume_db = -80 if value else -3
	if value: fx.stop()

func sound(bell:=false) -> void:
	if silent or AudioServer.get_driver_name()=="Dummy": return
	fx.stream = host.sound.toll.stream if bell else host.sound.latch.stream
	fx.pitch_scale = 1.65 if bell else 1.15
	fx.play()


func popup(value:String) -> void:
	if value!=last_caption:
		last_caption = value
		popped_at = clock
		line.text = value
		line.visible = not value.is_empty()
		if not line.visible: return
		var font := line.get_theme_font("font")
		var width := font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,27).x+48.
		line.size = Vector2(width,58)
		line.pivot_offset = line.size*.5
	if value.is_empty(): return
	var k := clampf((clock-popped_at)/.19,0.,1.)
	line.scale = Vector2.ONE*(.87+.13*smoothstep(0.,.78,k)+.046*sin(k*PI))
	line.position = Vector2(640.-line.size.x*.5,599.+11.*(1.-k))
	line.modulate.a = minf(1.,.52+k*2.)

func phrase(value:String,index:int) -> String:
	var parts := value.split(" ",false)
	var start := 0
	for i in parts.size():
		var tail := parts.size()-i-1
		var punct := parts[i].right(1) in [".","!","?",","]
		if tail==0 or (tail>=2 and (i-start>=5 or (punct and i-start>=2))):
			if i>=index: return " ".join(parts.slice(start,i+1))
			start = i+1
	return ""

func voice_clock(fallback:float) -> float:
	if not voice.playing: return fallback
	return maxf(0.,voice.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency())

func scene_cc() -> void:
	if spoken_line!=subtitle:
		spoken_since = elapsed
		spoken_line = subtitle
		if dialogue.has(subtitle):
			var path:String = dialogue[subtitle].path
			voice.stream = load(path) if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
			if voice.stream and AudioServer.get_driver_name()!="Dummy": voice.play()
	if subtitle.is_empty():
		popup("")
		return
	var speaker := subtitle.get_slice(": ",0)
	var words := subtitle.trim_prefix(speaker+": ")
	var index := 0
	if dialogue.has(subtitle):
		var starts:Array = dialogue[subtitle].starts
		var pos := voice_clock(elapsed-spoken_since)
		if pos>voice.stream.get_length():
			popup("")
			return
		index = maxi(0,starts.bsearch(pos,false)-1)
	else:
		index = mini(words.split(" ").size()-1,int((elapsed-spoken_since)*4.2))
	popup(speaker+": "+phrase(words,index))

func narration_cc(id:int) -> void:
	var starts:Array = CueTimes.STARTS[id]
	var pos := voice_clock(t)
	var index := maxi(0,starts.bsearch(pos,false)-1)
	popup(phrase(LINES[id],index) if pos<voice.stream.get_length()-.12 else "")

func narrate(id:int) -> void:
	var path := "res://stories/thursday_jars/audio/adam%d.wav"%id
	voice.stream = load(path) if FileAccess.file_exists(path+".import") or OS.has_feature("template") else AudioStreamWAV.load_from_file(path)
	if AudioServer.get_driver_name()!="Dummy": voice.play()

func go(next:int) -> void:
	phase = next
	t = 0
	meter = 0
	actions.clear()
	popup("")
	reel = [OPEN,NIGHT,MARCH,HORN].find(next)
	if reel>=0:
		narrate(reel)

	if phase==TWIST: missed = false
	match phase:
		TOAST:
			jars[4].get_child(1).position.y = .26
			jars[4].get_child(3).show()
			scene("quarter",16.)
		PRACTICE: scene("bottled" if full else "pretend",7.)
		DAY:
			if not met_milo: scene("temper",5.5)
		EMPTY: scene("refusal",7.)
		TWIST: scene("remember",4.)
		NIGHT:
			night = true
			for w in windows: w.material_override = leo.paint("252442")
			x = 18
			milo.position.x = 20
		CHASE:
			milo.position.x = 24
			milo.rotation.y = PI
			scene("test_friend",7.)
		SNEAK:
			driver.position.x = 24
			scene("drain",5.)
		MARCH: sound(true)
		RIDE:
			leo.show()
			x = 70
			scene("board",4.)
		REVEAL,HORN,PIER:
			x = 108
			milo.show()
			milo.rotation.y = PI
			driver.position = Vector3(110,0,-.65)
			milo.position = Vector3(106,0,-.3)
			if phase==PIER: scene("options",7.)
		AFTER:
			x = 0
			mom.show()
			neighbors[1].show()
			mom.rotation.y = PI
			neighbors[1].rotation.y = PI
			for w in windows: w.material_override = leo.paint(["ffd974","ff542d","28374c"][route])
			driver.hide()
			night = route!=0
			milo.position = Vector3(12,0,-.3)
			mom.position.x = 19
			rain.emitting = route==0
		CARD:
			done = true
			finished.emit(["morning","driver","quiet"][route])

func stage_location() -> void:
	hose.visible = phase in [SNEAK,PEEK,MARCH] or scene_id=="board"
	var old_room := 1 if kitchen.visible else 2 if market.visible else 0
	var indoors := phase in [OPEN,TOAST,PRACTICE] and aim.x<5.
	if phase in [DAY,SNEAK]: indoors = aim.x<3.9
	if scene_id=="temper": indoors = true
	var shopping := phase in [DAY,SNEAK] and x>=25.55 and x<28.55 and scene_id.is_empty()
	if scene_id in ["meet_vale","records","ledger"]: shopping = true
	if scene_id=="frost": shopping = elapsed<2.5
	if scene_id=="plan": indoors = elapsed>6.
	if phase==PASS and t<2.2: shopping = true
	kitchen.visible = indoors
	market.visible = shopping
	tool.visible = night and (not wrench or scene_id=="wrench")
	latch_gate.rotation.y = -1.45 if doorbell and night else 0.
	if indoors or shopping:
		street.hide()
		truck.hide()
		driver.hide()
		beam.hide()
		wave.visible = wave.visible and not shopping
	elif phase<=MARCH and scene_id!="brace":
		street.show()
	if phase<MARCH:
		mom.visible = indoors and phase!=SNEAK
		neighbors[2].visible = shopping
		neighbors[0].visible = street.visible and (not night or doorbell)
		neighbors[1].visible = street.visible and (not night or scene_id in ["decoy","plan","caught"])
		milo.visible = not indoors and not shopping and (phase!=SNEAK or scene_id=="drain")
		if scene_id=="dare":
			milo.position = Vector3(5.5,0,-.32)
			milo.show()
		elif phase==DAY: milo.position = Vector3(19,0,-.45)
		if scene_id=="test_friend":
			driver.visible = elapsed<3.4
			driver.position = Vector3(21.56,0,-1.2)
			milo.position.x = 22.74 if elapsed<3.4 else 24.
		if scene_id=="separated":
			milo.visible = elapsed<3.3
			driver.hide()
			truck.hide()
	if phase in [AFTER,CARD]:
		var morning := route==0 and x>16.45 and scene_id in ["","home"]
		kitchen.visible = morning
		kitchen.position.x = 18. if morning else 0.
		mom.visible = morning
		mom.position = Vector3(19.7,0,-1.62)
		neighbors[1].visible = not morning and route==0
		milo.visible = route==0 and not morning
		if morning:
			street.hide()
			if scene_id!="home": frame(19.16,1.38,5.68)
			jars[4].get_child(3).hide()
	if phase>=MARCH:
		neighbors[0].hide()
		neighbors[2].hide()
	if phase==SNEAK and scene_id=="frost" and not shopping:
		driver.show()
	if phase==SNEAK and scene_id=="plan" and not indoors:
		driver.show()
		driver.position = Vector3(24,0,-1.17)
	if phase in [DAY,SNEAK] and scene_id.is_empty() and (indoors or shopping):
		frame(clampf(x,26.25,28.1) if shopping else clampf(x,.38,2.22),1.38,5.1,0,.09)
	if phase in [DAY,SNEAK] and scene_id.is_empty():
		for target:float in [1.,8.,13.,27.]:
			var weight := 1.-smoothstep(0.,1.96,absf(x-target))
			leo.position.x -= .93*weight
			if weight>.55: leo.rotation.y = -PI*.66
	if scene_id=="plan" and elapsed>6.: tool.show()
	if scene_id=="wrench":
		tool.position.y = .71+smoothstep(.5,2.4,elapsed)*.49
		tool.rotation.z = .22*sin(elapsed*3)
	if scene_id=="gate": latch_gate.rotation.y = -1.53*smoothstep(.1,1.6,elapsed)
	var new_room := 1 if kitchen.visible else 2 if market.visible else 0
	if old_room!=new_room and phase in [DAY,SNEAK,AFTER] and scene_id.is_empty():
		room_fade = .23

func can_ring() -> bool:
	if x>4:
		for w in windows:
			if absf(w.position.x-x)<4 and w.material_override!=leo.paint("252442"):
				return true
	return false

func near(p:float) -> bool:
	return absf(x-p)<1.45

func finish_scene() -> void:
	voice.stop()
	spoken_line = ""
	popup("")
	if scene_id in ["home","round","ramp","separated"]:
		var destination := NIGHT if scene_id=="separated" else CARD
		scene_id = ""
		go(destination)
		return
	if scene_id=="board":
		milo.hide()
		scene("brace",5.)
		return
	if scene_id=="drain":
		for i in range(5,9): jars[i].get_child(3).hide()
		jars[12].get_child(3).show()
		scene("plan",9.)
		return
	if scene_id in ["bottled","pretend"]:
		bottle.get_child(1).position.y = .26
		bottle.get_child(3).visible = full
		popup("")
		scene("lesson",5.)
		return
	if scene_id=="quarter":
		leo.show()
		leo.rotation.y = PI
		leo.position = Vector3(0,0,.53)
		bottle.get_child(3).hide()
	if scene_id in ["saved","broken"]:
		loose_jar.hide()
		milo.hide()
		noise = 0. if rescued else .45
		crates.show()
	if scene_id in ["refusal","test_friend"]:
		milo.position.x = 24
		driver.hide()
	if scene_id=="brace": leo.rotation.y = -PI/2
	if scene_id=="lesson":
		jars[4].get_child(2).position.x = 0
		jars[4].get_child(1).position.y = .26
	if scene_id=="temper":
		jars[4].get_child(1).position.y = .26
		jars[4].get_child(3).hide()
	if scene_id=="plan":
		for i in range(5,9): jars[i].get_child(1).position.y = .26
	crates.position.x = drift
	scene_id = ""
	popup("")
	wave.hide()
	coin.hide()
	for bit in stream_bits: bit.hide()

func press(key:Key) -> void:
	if not scene_id.is_empty():
		if key==KEY_SPACE: finish_scene()
		return
	if key==KEY_SPACE and reel>=0:
		voice.stop()
		go(phase+1)
		return
	if spill:
		if key==KEY_F and int(spill_time)!=spill_attempt:
			spill_attempt = int(spill_time)
			if absf(fmod(spill_time,1.)-.5)<.21:
				rescued = true
				spill = false
				scene("saved",3.)
				sound()
			else: flash(false)
		return
	if key!=KEY_E and key!=KEY_F: return
	var e := key==KEY_E
	match phase:
		TOAST:
			if not e:
				sound()
				second_click = .19
				go(PRACTICE)
		DAY:
			if near(8) and e and not peeled:
				peeled = true
				scene("paper",2.8)
				labels[0].text = '—'
				sound()
			elif near(13) and peeled and e and not swapped:
				swapped = true
				labels[0].text = "Baguettes"
				labels[1].text = "Groceries"
				reaction = 3.
				scene("switched",3.)
			elif swapped and not doorbell and not e and (near(8) or near(13)):
				doorbell = true
				scene("prank",6.)
				sound(true)
				reaction = 3.
			elif near(18) and not e and not trust:
				last = -1
				go(GAME)
				if not played: scene("marbles",3.5)
				played = true
			elif near(27) and e: go(PASS)
		GAME:
			if e:
				go(DAY)
				scene("quit_game",2.6)
			elif int(t)!=last:
				last = int(t)
				if absf(fmod(t,1.)-.5)<.21:
					hits+=1
					flash(true)
					sound()
					if hits==3:
						trust = true
						go(DAY)
						scene("won",4.)
				else: flash(false)
		CHASE:
			if e and near(24):
				go(EMPTY)
		EMPTY:
			if e and near(20):
				go(SNEAK)
				sound()
				flash(true)
		SNEAK:
			if near(20) and not e and trust and not marble_found:
				marble_found = true
				scene("keepsake",3.5)
				flash(true)
			elif near(1) and e and not wrench:
				wrench = true
				scene("wrench",3.)
				flash(true)
			elif near(8) and doorbell and not e:
				x = 26
				scene("gate",4.)
				safe = true
				flash(true)
			elif near(13) and e and lure<=0:
				lure = 14
				scene("decoy",4.)
				sound(true)
			elif near(27):
				if e and not note:
					note = true
					scene("frost",5.)
					sound(true)
				elif not e and not ledger:
					ledger = true
					scene("ledger",5.)
					flash(true)
		PIER:
			if near(110) and e: go(TWIST)
			elif near(104) and not e:
				if full: end(1)
			elif near(113) and not e:
				surrendered = true
				end(2)
		AFTER:
			if e and x>=19 and (route!=1 or rang):
				scene(["home","round","ramp"][route],5.)
				return
			if route==1 and e and can_ring():
				rang = true
				if not showed_bell: scene("bell",2.7)
				showed_bell = true
				for w in windows:
					if absf(w.position.x-x)<4: w.material_override = leo.paint("252442")
				sound(true)
			if route==0 and near(12) and e and not rang:
				rang = true
				scene("even" if trust else "debt",4.)
				sound(true)

func end(which:int) -> void:
	route = which
	sound(true)
	go(AFTER)
	scene(["release","inherit","quiet"][route],7.)

func _physics_process(dt:float) -> void:
	var axis := float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
	step(dt,axis,Input.is_key_pressed(KEY_E))

func step(dt:float,axis:float,e:bool) -> void:
	clock+=dt
	gripping = e
	room_fade = maxf(0.,room_fade-dt)
	if second_click>0:
		second_click -= dt
		if second_click<=0: sound()
	score.volume_db = move_toward(score.volume_db,-26. if voice.playing or reel>=0 else -17.,dt*25.)
	feedback_time -= dt
	cues.queue_redraw()
	live_set(clock,dt)
	if not scene_id.is_empty():
		actions.clear()
		progress = -1.
		feedback_time = 0.
		# Keep the current shot through the last audible syllable.
		var previous := elapsed
		var triggered := direct(dt,clock)
		if voice.playing and (spoken_line!=subtitle or elapsed>=duration-.00001):
			elapsed = previous
			direct(0.,clock)
		if triggered: sound(scene_id in ["brace","frost","bell","release","test_friend"])
		stage_location()
		scene_cc()
		if elapsed>=duration-.00001 and not voice.playing: finish_scene()
		return
	if spill:
		spill_time += dt
		spill_pose(spill_time)
		gauge(fmod(spill_time,1.))
		render(dt,clock,0.)
		leo.arms[0].rotation.x = 1.38
		if spill_time>=3.:
			spill = false
			scene("broken",2.5)
			sound(true)
		return
	t+=dt
	reaction -= dt
	lure=maxf(0,lure-dt)
	var speed := 0.
	if phase in [DAY,CHASE,EMPTY,SNEAK,PIER,AFTER]:
		var pace:float = host.player.sprint if Input.is_key_pressed(KEY_SHIFT) else host.player.walk
		if phase==AFTER: pace = 1.2 if not Input.is_key_pressed(KEY_SHIFT) else 2.4
		if phase==PIER: pace = 2.7
		var old := x
		x = clampf(x+axis*pace*dt,102 if phase==PIER else 0,114 if phase==PIER else 21 if phase==AFTER else 28.3 if phase==DAY else 32)
		speed = (x-old)/dt
	leo.position = Vector3(x,0,.53)
	leo.visible = phase!=OPEN and phase!=PASS
	cap_hat.visible = route==1
	frost.scale = Vector3.ONE*(.08+sin(t*2)*.45+.48)
	var at_pier := phase in [REVEAL,HORN,PIER,TWIST]
	street.visible = phase<MARCH+1 or phase>=AFTER
	cargo.visible = phase==RIDE
	pier.visible = at_pier
	mirror.visible = cargo.visible
	truck.visible = phase in [PASS,SNEAK,PEEK,MARCH] or at_pier or (phase>=AFTER and route!=0)
	truck.position = Vector3(104 if at_pier else 30,0,-1.2)
	driver.visible = phase in [PASS,SNEAK,PEEK,MARCH] or at_pier
	beam.visible = phase==SNEAK
	wave.hide()
	marble.visible = phase in [DAY,GAME,EMPTY,SNEAK] and not marble_found
	marble.position = Vector3(20 if night else 18,.16,.3)
	bottle.get_child(3).visible = full or phase==TOAST and meter>0
	for i in range(5,9):
		jars[i].visible = phase>=NIGHT and street.visible
		jars[i].get_child(3).visible = phase<SNEAK
	if phase==DAY and (axis!=0 or t>4): moved = true
	progress = -1.
	actions.clear()
	if reel<0 and phase!=CARD: popup("")
	title.text = ""
	frame(x,1.28,6.25)
	if reel>=0:
		narration_cc(reel)
		if t>=voice.stream.get_length() and not voice.playing:
			go(phase+1)
			if not scene_id.is_empty(): return
	match phase:
		OPEN:
			leo.hide()
			if (t>voice.stream.get_length()*.54 and click_stage==0) or (t>voice.stream.get_length()*.54+.42 and click_stage==1):
				click_stage+=1
				sound()
			jars[4].get_child(1).position.y = .26+.18*(1.-smoothstep(.45,.55,t/voice.stream.get_length()))
			var u := t/voice.stream.get_length()
			jars[4].get_child(3).visible = u>.42
			if u<.28: frame(1.48,1.31,3.5-u*3,-.85)
			elif u<.62:
				frame(.98,1.46,2.9-u,-.8)
				trail(Vector3(1.7,1.58,-.62),Vector3(.54,1.42,-.9),(u-.28)/.25,"ff542d")
			elif u<.78: frame(1.7,1.61,1.9,-.69)
			else: frame(8+5*smoothstep(.78,1.,u),1.31,3.7,-.55)
		TOAST:
			frame(.55,1.21,3.7)
			actions["E"] = "Bottle anger"
			actions["F"] = "Fake the clicks"
			coin.show()
			coin.position = Vector3(2.06,1.09,-.76)
			meter = minf(1,meter+dt/1.2) if e else 0.
			gauge(meter)
			if meter>=1:
				full = true
				sound()
				go(PRACTICE)
		PRACTICE:
			frame(.54,1.32,2.1,-.9)
			var warm := fmod(t,3.)
			var vent := warm>=2.
			qte(warm/3.,2./3.)
			if vent:
				pulse(Vector3(.54,1.46,-.65),"ff3526",t)
				if e and warm>2.18 and not missed:
					missed = true
					meter = 0.
					flash(false)
			elif warm<dt:
				if meter<1 and not missed:
					flash(false)
				if meter>=1 and not missed:
					go(DAY)
					sound()
					flash(true)
				missed = false
			elif e:
				meter = minf(1.,meter+dt/1.2)
			jars[4].get_child(1).rotation.y = meter*PI
			jars[4].get_child(3).visible = phase==PRACTICE
			gauge(meter)
		DAY:
			if x>4.65 and not offered_prank:
				offered_prank = true
				scene("dare",6.)
			elif x>=16.3 and not met_milo:
				met_milo = true
				scene("friend",10.)
			if near(8) and not peeled: actions["E"] = "Peel label"
			if near(13) and peeled and not swapped: actions["E"] = "Swap labels"
			if swapped and not doorbell and (near(8) or near(13)): actions["F"] = "Ring bell"
			if near(18) and not trust:
				actions["F"] = "Play marbles"
			if x>=25.55 and not shop_intro:
				shop_intro = true
				scene("meet_vale",5.)
			if near(27): actions["E"] = "Watch with Vale"
		GAME:
			frame(18.3,1.24,4.8)
			leo.position.x = 17.13
			marble.position.y = .3+absf(cos(t*PI))*1.4
			var beat := fmod(t,1.)
			actions["E"] = "Leave game"
			gauge(beat)
		PASS:
			if t<2.2:
				frame(27,1.62,3.8-.5*t,-1.36)
				neighbors[2].arms[0].rotation.x = 2.6
				neighbors[2].arms[1].rotation.x = 2.6
			truck.position.x = 34-t*2.15
			driver.position.x = truck.position.x+1.8
			driver.position.z = .18
			if t>=2.2: frame(driver.position.x,2.19,3.45,0,-.25)
			pulse(driver.position+Vector3.UP*1.95,"d4ffff",t)
			if t>6: scene("separated",7.)
		NIGHT:
			var u := t/voice.stream.get_length()
			if u<.37: frame(16+4*u,1.5,8.7,0,.54)
			elif u<.75: frame(20,1.26,4.7-1.35*smoothstep(.37,.75,u),-.9)
			else:
				milo.position.x = 23.2+.8*smoothstep(.75,1.,u)
				frame(milo.position.x,1.34,3.13-.65*u)
				milo.rotation.y = -PI/2
			leo.hide()
			if u<.75: milo.position.x = 23.2
		CHASE:
			if near(24): actions["E"] = "Offer rematch" if trust else "Offer quarter"
		EMPTY:
			if near(20): actions["E"] = "Give feelings back"
		SNEAK:
			var sweep := 23.5+2.1*sin(t*1.33)
			driver.position.x = move_toward(driver.position.x,13 if lure>0 else 24,dt*4)
			driver.position.z = -1.17
			beam.rotation.y = sin(t*1.33)*.8
			pulse(Vector3(13 if lure>0 else sweep,.93,.43),"ff5031" if lure>0 else "fff3cc",clock)
			if lure<=0 and not safe and absf(x-sweep)<.78:
				x = 19
				if not warned: scene("caught",4.)
				warned = true
				flash(false)
			if note and near(27): pulse(driver.position+Vector3.UP*1.95,"d4ffff",clock)
			if x>26: safe = true
			if x<20: safe = false
			if near(20) and trust and not marble_found: actions["F"] = "Take lucky marble"
			if near(1) and not wrench: actions["E"] = "Take wrench"
			if near(8) and doorbell: actions["F"] = "Use gate"
			if near(13) and lure<=0: actions["E"] = "Lure driver"
			if x>=25.55 and not driver_warning:
				driver_warning = true
				scene("records",6.)
			if near(27):
				if not note: actions["E"] = "Ask about frost"
				if not ledger: actions["F"] = "Read ledger"
			if x>=28.55 and not left_shop:
				left_shop = true
				scene("loading",4.)
			if not near(30): meter = 0.
			if near(30):
				actions["E"] = "Trace the hose"
				meter = meter+dt if e else 0.
				gauge(meter/2.)
				if meter>=2: go(PEEK)
		PEEK:
			leo.hide()
			var scan := smoothstep(0.,3.8,t)
			frame(26.9+3.71*scan,1.28+.84*sin(scan*PI),3.48-.97*scan,.07)
			trail(Vector3(26.86,2.19,.11),Vector3(30.56,2.19,.11),fmod(t*.64,1.),"c391ff")
			if t>4: go(MARCH)
		MARCH:
			var u := t/voice.stream.get_length()
			leo.hide()
			driver.position = Vector3(24,0,-.67)
			if u<.2: frame(24,2.,3.4,-.67,-.18)
			elif u<.62: frame(24+3*u,1.35,8.,0,.75)
			else: frame(28,1.55,6.7-2*u)
			pulse(Vector3(28,1.5,0),"ffd974",t)
			for i in 3:
				var h:Hero = [mom,milo,neighbors[1]][i]
				var march_x := 21+minf(8,maxf(0,t-i*2)*.8)
				h.position = Vector3(march_x,smoothstep(27.,29.,march_x)*1.4,.22)
				h.visible = march_x<29
				h.animate(dt,Vector3.RIGHT*2,true)
				h.rotation.y = -PI/2
		RIDE:
			for i in streaks.size():
				streaks[i].position.x = fmod(i*2.4+clock*7,19.)-9.5
			var segment := int(t/7.5)
			var local := fmod(t,7.5)
			var force := 1. if segment%3==1 else -1.
			var looking := local>5.55
			mirror.visible = looking
			lean = -force if e else 0.
			leo.rotation.y = -PI/2
			leo.position = Vector3(69+lean*.25,0,.72)
			frame(70+drift*.22,1.52+.035*sin(t*11),6.9-.62*smoothstep(4.9,5.7,local))
			qte(local/7.5,.74)
			if looking:
				if e:
					noise+=dt*.7
					flash(false)
				elif not missed:
					missed = true
					flash(true)
			else:
				missed = false
				if e:
					drift = move_toward(drift,0,dt*1.6)
					noise = maxf(0,noise-dt*.18)
				else:
					if noise>.1: flash(false)
					drift = clampf(drift+force*dt*.65,-2,2)
					noise += dt*.28
			crates.position.x = drift
			crates.rotation.z = sin(clock*22)*noise*.08
			gauge(noise)
			if noise>=1:
				sound()
				noise = 0
				drift = 0
				t = segment*7.5
				flash(false)
			if t>=22.5 and not spill_done:
				spill = true
				spill_done = true
				scene("spill",4.)
			if t>=45: go(REVEAL)
		REVEAL:
			frame(110,1.94,3.44-.27*t,-.15)
			pulse(Vector3(110,1.94,.1),"d4ffff",t)
			if t>5: go(HORN)
		HORN:
			if t<6: frame(112+t*.25,2.6,10.-.24*t,-1,-.12)
			else: frame(110,1.94,2.7,0,-.16)
		PIER,TWIST:
			charge+=dt/90.
			if phase==PIER:
				if ledger and full: pulse(Vector3(105.8,1.6,.4),"ffcc66",clock)
				if near(104):
					if full: actions["F"] = "Become driver"
				if near(110): actions["E"] = "Open silence jar"
				if near(113): actions["F"] = "Give up fear"
				gauge(charge)
			else:
				var cycle := fmod(t,5.)
				var hot := cycle>(4.35 if wrench else 3.65)
				lean = 1. if e else 0.
				var help := (marble_found or rescued) and meter>=.5
				frame(110,1.68,4.45)
				leo.position.x = 109.26
				if help:
					milo.position.x = 110.87
					if not helped: scene("assist" if marble_found else "awake",3.6)
					helped = true
				if hot:
					pulse(Vector3(110,1.9,.12),"ff3526",t)
					if e:
						missed = true
						meter = maxf(0,meter-dt*.14)
						flash(false)
					elif not missed:
						missed = true
						flash(true)
				else:
					missed = false
					if e:
						meter+=dt*(2 if help else 1)/24.
				lid.get_child(1).rotation.y = meter*TAU*4
				lid.get_child(1).position.y = .26+.14*meter
				frost.scale *= 1.+meter
				lid.get_child(2).position.y = .26+meter*.09
				qte(cycle/5.,.87 if wrench else .73)
				gauge(meter)
				if meter>=.34 and not seal_open:
					seal_open = true
					scene("crack",2.6)
					sound()
				if meter>=1: end(0)
			if charge>=1 and phase!=AFTER: end(2)
		AFTER:
			if route==1: leo.rotation.y = PI
			for j in jars: j.get_child(3).visible = false
			if t<dt*1.5:
				mom.position = Vector3(19.7,0,-1.62)
				neighbors[1].position = Vector3(13,0,-1.6)
			if route==0:
				marble.visible = not marble_found or rang
				marble.position = Vector3(12+fmod(t,3.),.15+absf(sin(t*4))*.2,.23)
				if near(12) and not rang: actions["E"] = "Return marble" if marble_found else "Greet Milo"
			elif route==1:
				truck.position.x = x
				leo.position = Vector3(x+1.91,1.36,.27)
				frame(x,1.68,7.65)
				if not rang: pulse(Vector3(x+2,1.75,0),"ff5542",t)
				if can_ring(): actions["E"] = "Ring bell"
			else:
				truck.position.x = 21
				leo.position.y = smoothstep(16,21,x)*1.41
			if x>=19 and (route!=1 or rang):
				actions.clear()
				actions["E"] = ["Join Mom","Collect next street","Board truck"][route]
		CARD:
			if t<=dt*1.5: narrate(4+route)
			title.text = TITLES[route]
			narration_cc(4+route)
			actions["Enter"] = "Replay"
			actions["Esc"] = "Stories"
	if not scene_id.is_empty(): actions.clear()
	stage_location()
	render(dt,clock,speed)
	if phase==NIGHT and t/voice.stream.get_length()>.75:
		milo.animate(dt,Vector3.RIGHT*2,true)
	if phase==DAY and not met_milo:
		milo.arms[0].rotation.x = 1.3+.85*sin(clock*6)
	if phase==TOAST:
		expression(leo,lerpf(-1.,.2,meter))
		leo.head.rotation.y = .31
		leo.head.rotation.x = -.13
		mom.head.rotation.y = -.45
		if meter>0:
			trail(Vector3(0,1.35,.84),Vector3(.43,1.04,.85),meter,"ff542d")
	if phase==OPEN:
		var u := t/voice.stream.get_length()
		expression(mom,-1. if u<.42 else 1.)
		mom.arms[1].rotation.x = sin(PI*clampf((u-.19)/.45,0.,1.))*1.42
		if u>.78:
			for h in [neighbors[0],neighbors[1]]:
				h.arms[0].rotation.x = 1.45+.55*sin(t*8)
	if phase==PASS or phase==MARCH:
		driver.arms[0].rotation.x = 1.2+.3*sin(t*5)
		if t>=2.3 and t-dt<2.3: sound(true)
	if phase==GAME: milo.arms[0].rotation.x = .7+.6*sin(t*TAU)
	if phase==DAY and doorbell and reaction>0:
		for i in 2:
			neighbors[i].arms[i].rotation.x = 1.4+.44*sin(clock*9+i)
			neighbors[i].rotation.y = -1.9 if i==0 else 1.9
	if phase==RIDE:
		leo.chest.rotation.z = -.24*lean
		if e:
			for arm in leo.arms: arm.rotation.x = 1.35
	if phase==TWIST:
		leo.arms[0].rotation.x = 2.2
		driver.head.rotation.z = .15*sin(clock*8)*meter
		leo.rotation.y = -PI/2
		leo.chest.rotation.z = -.14*lean
		if helped:
			milo.rotation.y = PI/2
			milo.arms[1].rotation.x = 2.15
	if phase==RIDE: camera.rotation.z += .05*sin(t*TAU/7.5)
	if phase==AFTER and near(19) and route==0:
		mom.arms[0].rotation.x = 1.4
		mom.arms[1].rotation.x = 1.4

func gauge(v:float) -> void:
	progress = clampf(v,0.,1.)

func pulse(p:Vector3,c:String,seconds:float) -> void:
	wave.show()
	wave.position = p
	wave.scale = Vector3.ONE*(.25+fmod(seconds,1.1))
	wave.material_override = leo.paint(c)


const INK := Color("101c2af0")
const MINT := Color("89f2cf")
const RED := Color("ff826a")

func qte(fraction:float, limit:float) -> void:
	cycle_time = fraction
	release_at = limit

func keycap(center:Vector2, key:String, down:bool, tint:Color) -> void:
	var pos := center+Vector2(0,4 if down else -4)
	cues.draw_circle(center+Vector2(0,2),24,INK,true,-1,true)
	cues.draw_circle(pos,20,tint if down else Color.FLORAL_WHITE,true,-1,true)
	cues.draw_string(ThemeDB.fallback_font,pos+Vector2(-19,7),key,HORIZONTAL_ALIGNMENT_CENTER,38,21,INK)

func grip_ring(center:Vector2,beat:float,limit:float,pressed:bool) -> void:
	var cool := beat<limit
	var tint := MINT if cool else RED
	var radius := 37.
	cues.draw_circle(center,radius+6,INK,true,-1,true)
	for section in 2:
		var start := 0. if section==0 else limit
		var stop := limit if section==0 else 1.
		cues.draw_arc(center,radius,TAU*start-PI/2+.043,TAU*stop-PI/2-.043,72,MINT if section==0 else RED,5,true)
	var indicator := center+Vector2.UP.rotated(beat*TAU)*radius
	cues.draw_circle(indicator,7,INK,true,-1,true)
	cues.draw_circle(indicator,5,Color.WHITE,true,-1,true)
	keycap(center,"E",pressed,tint)
	var tag := "HOLD" if cool else "RELEASE"
	var y := center.y+45
	cues.draw_style_box(plate,Rect2(center.x-50,y,100,27))
	cues.draw_string(ThemeDB.fallback_font,Vector2(center.x-50,y+19),tag,HORIZONTAL_ALIGNMENT_CENTER,100,15,tint)

func stroke(a:Vector2,b:Vector2,color:Color) -> void:
	cues.draw_line(a,b,INK,8,true)
	cues.draw_line(a,b,color,4,true)

func draw_actions() -> void:
	if actions.is_empty(): return
	var font := ThemeDB.fallback_font
	var width := 0.
	var key_width := 60. if phase==CARD else 28.
	var hold := phase==TOAST or (phase==SNEAK and near(30))
	for key in actions:
		var extra := 58. if hold and key=="E" else 0.
		width = maxf(width,font.get_string_size(actions[key],HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+extra)
	width += key_width+54.
	var height := 12.+actions.size()*52.
	var origin := Vector2(640-width*.5,684-height)
	if phase==TOAST:
		var jar := camera.unproject_position(bottle.global_position)
		origin = jar+Vector2(85,-height*.5)
		origin.x = clampf(origin.x,24.,1256.-width)
		origin.y = clampf(origin.y,24.,670.-height)
	elif phase==CARD:
		origin = Vector2(640-width*.5,430)
	cues.draw_style_box(plate,Rect2(origin,Vector2(width,height)))
	var y := origin.y+32
	for key in actions:
		var center := Vector2(origin.x+18+key_width*.5,y)
		var is_hold := hold and key=="E"
		if is_hold and progress>0:
			cues.draw_arc(center,22,-PI*.5,TAU*progress-PI*.5,64,Color("ffcd70"),3,true)
		cues.draw_style_box(key_face,Rect2(origin.x+18,y-14,key_width,28))
		cues.draw_string(font,Vector2(origin.x+18,y+6),key,HORIZONTAL_ALIGNMENT_CENTER,key_width,18,INK)
		cues.draw_string(font,Vector2(origin.x+34+key_width,y+7),actions[key],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.FLORAL_WHITE)
		if is_hold:
			cues.draw_string(font,Vector2(origin.x+width-56,y+5),"HOLD",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("ffcd70"))
		y+=52

func draw_cues() -> void:
	if room_fade>0:
		cues.draw_rect(Rect2(0,0,1280,720),Color(.04,.06,.11,.84*room_fade/.23))
	if not scene_id.is_empty():
		cues.draw_rect(Rect2(0,0,1280,32),Color("0a1019"))
		cues.draw_rect(Rect2(0,688,1280,32),Color("0a1019"))
		if scene_id in ["lesson","brace","remember","marbles","spill"]:
			var f := elapsed/duration
			var down := f<(.58 if scene_id=="brace" else .53)
			var c := Vector2(640,524)
			if scene_id=="spill": c.x = 826
			if scene_id in ["marbles","spill"]:
				keycap(c,"F",absf(fmod(elapsed,1.)-.5)<.21,MINT)
			else:
				grip_ring(c-Vector2(0,22),f,.58 if scene_id=="brace" else .53,down)
		return
	draw_actions()
	var c := Vector2(640,650 if phase==DAY else 570)
	var target := x
	match phase:
		DAY: target = 27 if met_milo else 18
		PIER: target = 110
		CHASE: target = 24
		EMPTY: target = 20
		SNEAK: target = 30 if safe or lure>0 else 13
		AFTER: target = 19 if x<19 else x
	if absf(target-x)>2. and actions.is_empty() and (phase!=DAY or moved):
		var side := signf(target-x)
		var tip := Vector2(640+side*(588+5*sin(clock*4)),390)
		stroke(tip,tip+Vector2(-12*side,12),MINT)
		stroke(tip,tip+Vector2(-12*side,-12),MINT)
	if not spill and phase in [PRACTICE,RIDE,TWIST]:
		c.y = 532
		grip_ring(c,cycle_time,release_at,gripping)
	elif phase==GAME or spill:
		c.y = 643 if spill else 533
		keycap(c,"F",absf(progress-.5)<.21,MINT)
		for i in 3:
			var lit := i>=int(spill_time) if spill else i<hits
			cues.draw_circle(c+Vector2((i-1)*18,-37),6,MINT if lit else INK)
		stroke(c+Vector2(-70,38),c+Vector2(70,38),Color.SLATE_GRAY)
		stroke(c+Vector2(-29,38),c+Vector2(29,38),MINT)
		cues.draw_circle(c+Vector2(140*progress-70,38),6,Color.WHITE)
	elif phase==DAY and not moved:
		keycap(c+Vector2(-28,0),"A",sin(clock*5)<0,MINT)
		keycap(c+Vector2(28,0),"D",sin(clock*5)>0,MINT)
	if not spill and progress>=0 and phase in [PRACTICE,TWIST,RIDE,PIER,AFTER]:
		var left := c+Vector2(-72,91)
		cues.draw_line(left,left+Vector2(144,0),INK,12,true)
		for edge in [left,left+Vector2(144,0)]: cues.draw_circle(edge,6,INK,true,-1,true)
		if progress>0:
			var fill := RED if phase in [RIDE,PIER] else MINT
			var end_point := left+Vector2(144*progress,0)
			cues.draw_line(left,end_point,fill,6,true)
			for edge in [left,end_point]: cues.draw_circle(edge,3,fill,true,-1,true)
	if feedback_time>0:
		var p := c+Vector2(88,0)
		if feedback_good:
			stroke(p+Vector2(-10,0),p+Vector2(-3,7),MINT)
			stroke(p+Vector2(-3,7),p+Vector2(11,-9),MINT)
		else:
			stroke(p-Vector2(9,9),p+Vector2(9,9),RED)
			stroke(p-Vector2(9,-9),p+Vector2(9,-9),RED)
