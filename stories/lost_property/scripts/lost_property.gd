extends "res://stories/lost_property/scripts/lost_stage.gd"

signal finished(route:String)
enum {TOOTH, SCRATCH, WALK, CALL, BOW, DRAG, CHASE, SAVE, FREE, WINDOW, PLAN, CHOOSE, LIFT, SHUT, KNOCK, ROOM, CLAP, TEST, DECIDE, COPIES, RETURN, END}
var phase := TOOTH
var time := 0.
var clock := 0.
var speed := 0.
var progress := 0.
var released := true
var lifted := false
var give := false
var taps := 0
var beat := -1
var cam := Camera3D.new()
var fill_light := OmniLight3D.new()
var overlay := CanvasLayer.new()
var caption := Label.new()
var prompt := preload("res://stories/lost_property/scripts/lost_prompt.gd").new()
var idle_walk := 0.
var speaker := Label.new()
var tone := AudioStreamPlayer.new()
var dialogue := preload("res://stories/lost_property/scripts/lost_dialogue.gd").new()
var jaw:MeshInstance3D
var lips := 0.
var steps := AudioStreamPlayer.new()
var stride := 0.
var hit := AudioStreamPlayer.new()
var score := AudioStreamPlayer.new()
var knock := AudioStreamPlayer.new()
var host:Node
var muted := false
var focus := Vector3.ZERO
var radius := 0.
var lines:Dictionary[String,String] = {}

func _ready() -> void:
	host = get_parent()
	position.x = 300
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	build()
	build_classroom()
	for node in [cam,fill_light,overlay,tone,dialogue,steps,hit,score,knock]: add_child(node)
	for line:String in dialogue.TAKES: lines[dialogue.TAKES[line]] = line
	fill_light.light_energy = 4.7
	fill_light.omni_range = 8
	fill_light.light_color = Color("ffe3c5")
	cam.fov = 39
	cam.make_current()
	overlay.layer = 10
	for l:Label in [caption,speaker]:
		overlay.add_child(l)
		l.size = Vector2(1280,44)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_constant_override("outline_size",9)
		l.add_theme_color_override("font_outline_color",Color("101828"))
		l.add_theme_font_size_override("font_size",39 if l==caption else 20)
	caption.position.y = 596
	caption.pivot_offset = Vector2(640,26)
	caption.modulate = Color("ffde66")
	overlay.add_child(prompt)
	speaker.position.y = 568
	speaker.modulate = Color("ffc874")
	jaw = kid.oval(janitor.head,Vector3(0,-.17,-.298),Vector3(.17,.025,.028),"361622")
	steps.volume_db = -14
	hit.stream = preload("res://shared/audio/coastal/latch.wav")
	hit.volume_db = -12
	knock.stream = preload("res://stories/curfew/audio/knock.wav")
	tone.stream = whistle_sound()
	muted = host.sound.muted
	const TRACK := "res://audio/inthistown_numbers.mp3"
	if FileAccess.file_exists(TRACK) or ResourceLoader.exists(TRACK):
		var music:AudioStreamMP3 = load(TRACK) if ResourceLoader.exists(TRACK) else AudioStreamMP3.load_from_file(TRACK)
		if music:
			music.loop = true
			score.stream = music
			score.volume_db = -26.
			score.play()
			score.stream_paused = muted
	step(.001,0,false,false)

func whistle_sound() -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = 44100
	var data := PackedByteArray()
	data.resize(88200)
	for i in 44100:
		var t := float(i)/44100.
		data.encode_s16(i*2,int(12000*sin(TAU*1250*t+2*sin(TAU*5*t))*minf(1.,minf(t,1.-t)*30.)))
	wav.data = data
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = 44100
	return wav

func enter(next:int) -> void:
	phase = next
	time = 0
	speed = 0
	progress = 0
	released = false
	if next in [SCRATCH,BOW,DRAG,FREE,LIFT,SHUT,ROOM,TEST] and not muted and AudioServer.get_driver_name()!="Dummy":
		hit.pitch_scale = .62 if next==SHUT else 1.14
		hit.play()

func say(id:String,nameplate:String="YOU") -> void:
	caption.text = lines.get(id,id)
	speaker.text = "KIT" if id.begins_with("valf_") else nameplate

func shot(x:float,y:float,distance:float,z:float=0.,yaw:float=0.,pitch:float=.155) -> void:
	focus = Vector3(x,y,z)
	radius = distance
	cam.position = focus+radius*Vector3(sin(yaw),pitch,cos(yaw))
	cam.look_at(global_position+focus)
	fill_light.position = focus+Vector3(-1.5,2.1,2.45)

func _physics_process(dt:float) -> void:
	var axis := float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
	step(dt,axis,Input.is_key_pressed(KEY_E),Input.is_key_pressed(KEY_F))

func step(dt:float,axis:float,e:bool,f:bool) -> void:
	time += dt
	clock += dt
	if not e and not f: released = true
	var scene := phase
	if scene<ROOM: street(dt,axis,e,f)
	else: classroom(dt,e,f)
	update_hint(dt,axis,e,f)
	var line := caption.text
	var amplitude := dialogue.speak(line,dt,muted)
	if line in dialogue.TAKES:
		caption.text = dialogue.word_at(line)
		caption.scale = Vector2.ONE*(1.+.12*exp(-22.*dialogue.word_age))
		speaker.visible = not caption.text.is_empty()
	else:
		speaker.show()
		caption.scale = Vector2.ONE
	lips = lerpf(lips,amplitude,1.-exp(-dt*38.))
	jaw.scale.y = .02+(.11*lips if speaker.text=="JANITOR" else 0.)
	tone.volume_db = -27 if dialogue.elapsed<dialogue.duration else -16
	if score.stream:
		score.stream_paused = muted
		score.volume_db = move_toward(score.volume_db,-48. if phase==KNOCK else -26. if dialogue.elapsed<dialogue.duration else -17.,dt*25.)
	if muted: knock.stop()
	if phase==END and time==0: finished.emit("shut" if give else "lift")

func street(dt:float,axis:float,e:bool,f:bool) -> void:
	var pulling := e and released
	var old := kid.position.x
	var walking := phase in [WALK,CHASE,WINDOW]
	if walking:
		var limit := 11. if phase==WALK else 19. if phase==CHASE else 27.
		var pace:float = host.player.sprint if Input.is_key_pressed(KEY_SHIFT) else host.player.walk
		speed = move_toward(speed,axis*pace,host.player.acceleration*dt)
		if me.position.x>=limit and axis>0: speed = 0
		me.position.x = clampf(me.position.x+speed*dt,limit-(11. if phase==WALK else 8.),limit)
		if absf(speed)>.1: me.rotation.y = lerp_angle(me.rotation.y,-signf(speed)*PI/2,1-exp(-14*dt))
		shot(me.position.x+1.6,1.35,7.2)
		var minimum := 3.05 if phase==WALK else 2.1 if phase==CHASE else 2.
		if me.position.x>=limit and time>=minimum:
			enter(phase+1)
			me.rotation.y = -2.1
	me.animate(dt,Vector3(speed,0,0),true)
	janitor.animate(dt,Vector3.ZERO,true)
	if walking:
		stride += absf(speed)*dt
		if stride>1.46:
			stride = 0
			if not muted and AudioServer.get_driver_name()!="Dummy":
				steps.stream = host.sound.samples[int(clock*11)%5]
				steps.play()
	var sounding := false
	var alarm := false
	var k := kid.position
	var bow := 0.
	var reach := 0.
	coin.hide()
	mark.visible = phase>SCRATCH or (phase==SCRATCH and time>3.1)
	pin.visible = phase<FREE or (phase==FREE and time<.69)
	coat.visible = phase>=WALK and phase<=FREE
	match phase:
		TOOTH:
			say("adam_rule")
			if time>4.35: say("adam_tooth")
			sounding = pulling
			if pulling: progress = minf(1,progress+dt/6.95)
			desk.position.x = lerpf(7,1.35,progress)
			desk.position.y = absf(sin(progress*32))*.13
			desk.rotation.z = sin(progress*33)*.095
			k.x = .8
			k.z = -.63
			reach = 1.
			if time<1.55: shot(.8,1.17,2.45-.52*smoothstep(0,1.55,time),-.63,-.32)
			else: shot(desk.position.x*.5,1.,maxf(4.,desk.position.x*.95+1.9),0,.1)
			if progress>=1: enter(SCRATCH)
		SCRATCH:
			# The family knock is easy to mistake for a loose drawer on first viewing.
			if time<1.6:
				var bump := 0 if time<.18 else 1 if time<.6 else 2 if time<1.23 else 3
				if bump>0 and beat!=bump and not muted and AudioServer.get_driver_name()!="Dummy":
					knock.pitch_scale = .72 if bump==3 else 1.6
					knock.play()
				beat = bump
			desk.position.y = 0
			if beat>0 and time<1.6: desk.position.y = .06*exp(-12.*(time-float([0.,.18,.6,1.23][beat])))
			desk.rotation.z = 0
			k.x = .31
			k.z = .04
			say("adam_desk")
			shot(1.1,.78,2.35,0,.31,.33)
			if time>1.65:
				tooth.hide()
				coin.show()
				reach = 1.
				coin.position = Vector3(.81+.045*sin(time*17),.8+.055*cos(time*14),.16)
				say("valf_initial")
			if time>3.9:
				shot(.42,1.17,2.4,0,-.26,-.05)
				say("valf_test")
			if time>6.65: enter(WALK)
		WALK:
			k.x = move_toward(k.x,16,dt*7.7)
			k.z = -.43
			say("adam_rain")
			rain.emitting = time>1
		CALL:
			sounding = pulling
			k.x = move_toward(k.x,12.25,dt*1.55 if pulling else 0.)
			shot((11+k.x)*.5,1.1,4.3+(k.x-12)*.48)
			say("adam_coat")
			reach = .8
			bow = -.32 if pulling else .31
			if k.x<=12.26: enter(BOW)
		BOW:
			shot(12.2,1.,3.45,0,-.28,-.04)
			bow = .92*sin(PI*clampf(time/1.5,0,1))
			say("valf_bow")
			if time>2.8: enter(DRAG)
		DRAG:
			alarm = true
			reach = 1.
			bow = -.45
			shot(12.4,1,2.7,0,-.28,-.04)
			say("adam_silence")
			if time>1.75:
				k.x = move_toward(k.x,22,dt*4.1)
				shot(k.x-.9,1.15,5.8)
				say("valf_pin")
			if k.x>=22: enter(CHASE)
		CHASE:
			alarm = true
			say("adam_badges")
		SAVE:
			alarm = true
			sounding = pulling
			if pulling: progress = minf(1.,progress+dt*.52)
			shot(20.65,1.05,4.95,0,.24,.29)
			reach = 1.
			bow = -.24
			k.x = move_toward(k.x,20.05 if pulling and progress>=1 else 22.,dt*(1.18 if pulling else 1.75))
			say("adam_sleeve")
			if progress<1: say("adam_shop")
			if k.x<20.42 or (not e and old<20.42):
				say("valf_now")
				shot(19.56,1,3.45)
				me.arms[0].rotation.x = 1.55
				if not e: enter(FREE)
		FREE:
			k.x = move_toward(k.x,20.,dt)
			bow = .57*(1.-smoothstep(0.,1.2,time))
			shot(20+3*smoothstep(.15,.78,time),1.15,4+4*smoothstep(.1,.9,time))
			if dialogue.current=="Now!" and dialogue.elapsed<dialogue.duration: say("valf_now")
			else: say("adam_window")
			if time>3.18: enter(WINDOW)
		WINDOW:
			k.x = me.position.x-1
			say("adam_uniforms")
		PLAN:
			alarm = true
			k.x = 26.45
			k.z = .25
			shot(28,1.74,2.4,-2.92,-.19)
			say("adam_brass")
			whistle.rotation.z = .065*sin(time*39)
			if time>3.4:
				say("valf_detention")
				coin.show()
				coin.position = Vector3(26.8,1,.58)
				shot(26.45,1.1,3.1,0,.24)
				reach = 1
			if time>6.95:
				say("adam_air")
				tooth.show()
				tooth.global_position = global_position+k+Vector3(.19*(1.-smoothstep(8.1,9.1,time)),.83+.37*smoothstep(8.1,9.1,time),.34)
			if time>9.25:
				tooth.hide()
				shot(27.4,1.55,6.7)
				say("adam_tooth_back")
			if time>11.1: enter(CHOOSE)
		CHOOSE:
			shot(27.15,1.49,7.2)
			alarm = true
			say("valf_warning")
			if released and e!=f:
				if lifted!=e: progress = 0.
				lifted = e
				progress = minf(1.,minf(time/4.28,progress+dt*.83))
			else: progress = move_toward(progress,0,dt*2)
			sash.position.y = lerpf(2.25,3.38 if lifted else .59,progress)
			if progress>=1: enter(LIFT if lifted else SHUT)
		LIFT:
			sounding = time<2
			shot(27.7,1.18,6.2)
			var fly := smoothstep(.38,1.85,time)
			office.position = Vector3(28,.55*(1-fly)+.29*sin(PI*fly),lerpf(-3.2,.67,fly))
			office.rotation.y = fly*.25
			janitor.rotation.x = -.9*sin(PI*clampf(time/2,0,1))
			say("valf_duck")
			if time>2.5:
				k.x = move_toward(k.x,27.05,dt*1.75)
				k.z = .8
				bow = .67*(1.-smoothstep(4.1,4.85,time))
				shot(27.45,.87,3.45,.67)
				say("adam_stop")
			if time>4.45:
				coin.show()
				coin.position = Vector3(27.4,.81+.06*sin(time*14),1.2)
				say("valf_finals")
			if time>6.55:
				say("adam_initial")
				shot(30.95,2.3,3.,-1.85)
				if time>7.95:
					sounding = time<8.65
					var hop := smoothstep(8.1,9.35,time)
					school.position = Vector3(28,2.1*sin(PI*hop),-2+2.25*hop)
					school.rotation.z = .14*sin(TAU*hop)
					shot(28,2.38,11.6,0,-.16,-.02)
					k.z = 1.65
					k.x = 26.7
					bow = .9*smoothstep(8.9,9.35,time)
			if time>9.65: enter(KNOCK)
		SHUT:
			shot(27.15,1.5,7.2)
			say("adam_school")
			k.x = 26.42+smoothstep(.4,1.7,time)-4*smoothstep(3,5,time)
			reach = 1.-smoothstep(2.,3.,time)
			sash.position.x = .07*sin(time*55)*exp(-4*absf(time-.62))
			if time>2.: say("valf_arms")
			if time>4.8:
				shot(29.55,2.12,2.65,-3.05)
				sash.hide()
				janitor.rotation.y = PI
				janitor.head.rotation.z = -.14*smoothstep(5.,5.75,time)
				janitor.arms[1].rotation.x = 1.2*smoothstep(5.6,6.45,time)
				say("sully_present","JANITOR")
			if time>8.:
				say("adam_owners")
				shot(28,1.46,4.7,-1.55)
				sounding = time>8.75 and time<9.8
				if time>9.3: shot(26.85,1.32,7.3)
			if time>10.8: enter(KNOCK)
		KNOCK:
			knock_puzzle(e,f)
	if phase==CHOOSE:
		me.position = Vector3(29.8,0,-1.41)
		me.rotation.y = .55
		me.arms[1].rotation.x = clampf(sash.position.y*1.16,0,2.8)
	elif phase in [LIFT,SHUT]: me.position.x = move_toward(me.position.x,32,dt*3.5)
	kid.position = k
	pose(dt,old,bow,reach,sounding,alarm)

func pose(dt:float,old:float,bow:float,reach:float,sounding:bool,alarm:bool) -> void:
	var k := kid.position
	me.visible = phase not in [SCRATCH,PLAN,LIFT,SHUT,KNOCK] and not (phase==TOOTH and time<1.55)
	var moving := phase in [WALK,WINDOW]
	spare.visible = phase>=CHOOSE or (phase==PLAN and time>9.15)
	kid.animate(dt,Vector3((k.x-old)/dt if moving else 0.,0,0),true)
	kid.rotation.y = lerp_angle(kid.rotation.y,-PI/2 if moving else PI,1.-exp(-14*dt))
	kid.chest.rotation.x -= bow
	var smug := phase==BOW or phase==SCRATCH and time>3.9 or phase==LIFT and time>4.45 and time<6.55
	var panic := phase in [DRAG,SAVE] or phase==LIFT and time>6.55
	kid.head.rotation.z += .19 if smug else -.12 if panic else .04*sin(clock*3)
	kid.head.rotation.y += .32 if panic else -.22 if smug else 0.
	kid.brows[0].position.y = .104 if smug or panic else .058
	kid.brows[1].position.y = .092 if panic else .058
	mouth.rotation.z = .24 if smug else 0.
	mouth.scale.x = .085 if panic else .21 if smug else .16
	if smug: kid.eyes[1].scale.y *= .48
	if panic:
		kid.chest.rotation.z += .18
		kid.arms[1].rotation.x += 1.2+.35*sin(clock*15)
	if phase==SCRATCH and time<1.65:
		var flinch := sin(PI*clampf(time/.62,0,1))
		kid.chest.rotation.x += .4*flinch
		for arm in kid.arms: arm.rotation.x += 1.55*flinch
	kid.arms[0].rotation.x += reach*1.36
	kid.arms[1].rotation.z -= .48*reach
	if phase in [CALL,DRAG,SAVE]:
		kid.legs[0].rotation.x += .47
		kid.legs[1].rotation.x -= .36
	for i in 2:
		if alarm:
			kid.eyes[i].scale.y *= 1.35
			kid.brows[i].rotation.z *= -1.55
	mouth.scale.y = .028+(.125*lips if speaker.text=="KIT" else .042 if alarm else 0.)
	if speaker.text=="KIT":
		kid.head.rotation.x += .105*lips
		kid.brows[0].rotation.z += .28*lips
		if phase==CHOOSE and dialogue.elapsed<dialogue.duration:
			var pointing := 0 if time<1.8 else 1
			kid.arms[pointing].rotation.z += (1. if pointing==1 else -1.)*1.25
			kid.head.rotation.y = .35 if pointing==0 else -.35
	if sounding and phase!=LIFT: me.arms[0].rotation.x += 1.67
	if phase==FREE: me.arms[0].rotation.x += 1.5*(1-smoothstep(0,.8,time))
	coat.position = k+Vector3(0,.76,0)
	if phase==DRAG:
		coat.position = Vector3(12.25,.76-.53*smoothstep(.6,1.4,time),-.3)
	elif phase in [CHASE,SAVE]:
		coat.position = Vector3(12.25,.23,-.3).lerp(Vector3(k.x-.48,.65,.05),smoothstep(0,1,progress))
		coat.rotation.z = 1.3
	elif phase==FREE: coat.position.y = .22
	pin.position = k+Vector3(.17,.9,.34)
	if alarm: pin.position.x += .19+.04*sin(clock*32)
	if phase==FREE: pin.position = Vector3(20.3,1,.1).lerp(Vector3(28,1.6,-2.5),smoothstep(0,.7,time))
	for line in tracks:
		var length := clampf(k.x-12.,.01,10.) if phase==DRAG else 10. if phase>=CHASE else .01
		line.scale.x = length/.1
		line.position.x = 12+length/2
	if phase<KNOCK:
		for i in pupils.size():
			var child := pupils[i]
			var shirt := shirts[i]
			var run := (phase==SHUT and time>2+i*.33) or phase==LIFT and time>1.85
			var slide := smoothstep(0,.64,time) if phase==SHUT else 0.
			var target := Vector3(27+i,1.28,-1.78)
			var pull := smoothstep(9.32+i*.17,10.27+i*.17,time) if phase==SHUT else 0.
			if pull>0:
				child.position = Vector3(13,0,-.69).lerp(target-Vector3.UP*.76,pull)
				child.position.y += .85*sin(PI*pull)
				child.rotation.y = lerpf(PI/2,PI,pull)
			elif run:
				child.position.x = move_toward(child.position.x,13,dt*4)
				child.rotation.y = PI/2
			else: child.position = Vector3(23.7+i*.85,0,-.69).lerp(target-Vector3.UP*.8,slide)
			child.animate(dt,Vector3(-4 if run and pull==0 else 0,0,0),true)
			child.arms[0].rotation.x += 1.8 if not run else 0.
			if pull>0:
				for arm in child.arms: arm.rotation.x = 2.6*sin(PI*pull)
			shirt.position = target if slide>=1 else child.position+Vector3.UP*.77
			if phase==SHUT: shirt.position.y += .14*sin(25*time+i)*sin(PI*smoothstep(8.75,9.85,time))
			shirt.rotation.z = .12*sin(clock*18) if alarm else 0.
	rain.position = Vector3(focus.x,6,0)
	ring.visible = sounding or alarm
	ring.position = (k if phase==LIFT else me.position)+Vector3(0,1.32,.4) if sounding else Vector3(minf(28,focus.x+radius*.48),1.55,-.65)
	if phase==SHUT and sounding: ring.position = Vector3(28,1.4,-1.4)
	ring.scale = Vector3.ONE*(.11+fmod(clock*1.45,1.))
	tone.pitch_scale = 1.25 if phase==LIFT else 1. if sounding else .61
	play_tone(sounding or (alarm and fmod(clock,2.5)<.7))

func play_tone(active:bool) -> void:
	if active and not muted and AudioServer.get_driver_name()!="Dummy":
		if not tone.playing: tone.play()
	else: tone.stop()

func knock_puzzle(e:bool,f:bool) -> void:
	if not lifted:
		for child in pupils: child.hide()
		for shirt in shirts: shirt.hide()
	var cycle := fmod(time,4.6)
	var pulse := 0 if cycle<.8 else 1 if cycle<1.22 else 2 if cycle<1.85 else 3
	if beat!=pulse:
		beat = pulse
		if beat>0 and not muted and AudioServer.get_driver_name()!="Dummy":
			knock.pitch_scale = .72 if beat==3 else 1.6
			knock.play()
	var since := cycle-float([0.,.8,1.22,1.85][pulse])
	office.position.y = .085*exp(-9.*since) if pulse>0 else 0.
	office.rotation.y = 0.
	shot(28,.82,2.35,office.position.z)
	var pattern := ["","•","•   •","•   •   —"]
	say(pattern[pulse],"OUR BEDROOM KNOCK   /   INSIDE THE DESK")
	if time>2.1 and released and e!=f:
		released = false
		taps = taps+1 if e==(taps<2) else 0
		if not muted and AudioServer.get_driver_name()!="Dummy": hit.play()
		if taps==3: enter(ROOM)

func classroom(dt:float,e:bool,f:bool) -> void:
	rain.emitting = false
	ring.hide()
	knock.stop()
	var original := doubles[0]
	original.show()
	me.show()
	me.position = Vector3(62.35,0,.12)
	me.rotation.y = PI
	kid.position = Vector3(59.15,0,.1)
	kid.rotation.y = PI
	original.position = Vector3(57.65,0,.1)
	for actor:Hero in [me,kid,original]: actor.animate(dt,Vector3.ZERO,true)
	mouth.scale = Vector3(.13,.05,.025)
	kid.brows[0].position.y = .1
	coat.visible = phase>=TEST
	coat.rotation.z = 0.
	coat.position = me.position+Vector3(0,.9,.04)
	shot(60,1.32,7.6)
	var sounding := false
	match phase:
		ROOM:
			say("adam_copies")
			drawer.position.z = -1.2+smoothstep(0,.9,time)*.64
			var escape := smoothstep(11.9,13.6,time)
			original.position.z = lerpf(-1.82,.1,escape)
			original.position.y = 1.1*sin(PI*escape)
			if time<1.3:
				shot(60,.68,1.85+time*2,-.7)
			elif time<8.9:
				shot(60,1.95,10.-.36*time,-2.5,.19-.04*time,.33)
			elif time<12.4: shot(57.65,.98,2.65,-1.2)
			else:
				shot(58.4,1.12,3.85,.1)
				kid.head.rotation.y = .55
				original.head.rotation.y = -.55
			if time>15.9: enter(CLAP)
		CLAP:
			shot(58.4,1.1,3.75,.1)
			say("WHICH ONE IS KIT?","TUESDAY   /   DETENTION")
			if released and e: enter(TEST)
		TEST:
			say("adam_bowing")
			if time<4.1:
				shot(62.35,1.2,3.15,.1,-.23)
				for i in 2:
					me.arms[i].rotation.x = 1.45
					me.arms[i].rotation.y = (i*2-1)*.64*exp(-12*absf(time-3.1))
			elif time<8.4:
				shot(58.5,1.,4.2,.1)
				for actor:Hero in [kid,original]:
					actor.chest.rotation.x -= .92*sin(PI*smoothstep(4.45,5.98,time))
				original.arms[0].rotation.z -= smoothstep(6.4,7.2,time)*1.65
				original.head.rotation.y = -.6
			elif time<11.3: shot(62.35,1.12,1.45,.38)
			else:
				me.hide()
				coat.hide()
				shot(62.35,.65,1.65,-.78)
			if time>13.1: enter(DECIDE)
		DECIDE:
			say("WHO GETS THE WHISTLE?","DESK 20   /   YOUR NAME")
			if released and e!=f:
				if give!=f: progress = 0.
				give = f
				progress += dt*.75
				if progress>=1: enter(RETURN if give else COPIES)
			else: progress = 0.
		RETURN, COPIES, END:
			var t := time if phase!=END else 17.
			if give:
				say("adam_reverse")
				sounding = t>1.65 and t<3.35
				kid.arms[0].rotation.x = 1.7 if sounding else 0.
				var fly := smoothstep(6.5,9.05,t)
				me.position.x -= 2.46*fly
				me.position.y = 1.12*sin(PI*fly)
				me.rotation.z = .37*sin(PI*fly)
				coat.position = me.position+Vector3(0,.9,.04)
				if t>3.5 and t<6.3: shot(60,.74,2.35,-.45)
				elif t>8.3:
					shot(59.5,1.04,3.65,.2,-.12)
					kid.arms[0].rotation.z -= 1.45
					me.arms[1].rotation.z += 1.42
					kid.head.rotation.z = .26
					me.head.rotation.z = -.22
				if time>16.25 and phase!=END: enter(END)
			else:
				sounding = t<1.65
				me.arms[0].rotation.x = 1.7 if sounding else 0.
				shot(60,.96,8.8)
				original.position.x = 56.9
				kid.position.x = 57.92
				for i in range(1,doubles.size()):
					var copy := doubles[i]
					var jump := smoothstep(i*1.25,i*1.25+.95,t)
					copy.visible = jump>0
					copy.position = Vector3(60,.5,-.65).lerp(Vector3(57.92+i*.97,0,.48),jump)
					copy.position.y += sin(PI*jump)*1.45
					copy.animate(dt,Vector3.ZERO,true)
					copy.chest.rotation.x -= .94*sin(PI*smoothstep(6.2,7.7,t))
				say("KIT   ×   %02d"%mini(6,2+int(t/1.25)),"REPLACEMENTS DISPENSED")
				if time>8.25 and phase!=END: enter(END)
			if phase==END:
				say("FINDERS KEEPERS" if give else "A BUNK FOR SIX","LOST PROPERTY   /   ENDING %d OF 2"%(2 if give else 1))
	if phase>=DECIDE:
		whistle.visible = not (give and (phase==END or phase==RETURN and time>5.9))
		var handoff := smoothstep(0,1.5,time) if phase==RETURN else 1. if give and phase==END else 0.
		whistle.global_position = global_position+(me.position+Vector3(-.32,1.2,.42)).lerp(kid.position+Vector3(.27,1.16,.4),handoff)
		whistle.rotation.z = 0.
	ring.visible = sounding
	ring.position = whistle.global_position-global_position
	ring.scale = Vector3.ONE*(.1+fmod(clock*1.45,1.))
	play_tone(sounding)


func update_hint(dt:float,axis:float,e:bool,f:bool) -> void:
	var target := Vector3.ZERO
	var items := PackedStringArray()
	var fill := 0.
	idle_walk = idle_walk+dt if phase in [WALK,CHASE,WINDOW] and axis<=0 else 0.
	match phase:
		TOOTH:
			if time>1.75 and progress<1.:
				target = desk.position+Vector3.UP*1.04
				items = ["E","Hold to whistle"]
				fill = progress
		WALK, CHASE, WINDOW:
			if idle_walk>.85:
				target = me.position+Vector3.UP*1.95
				items = ["D","Follow Kit" if phase==WALK else "Reach Kit" if phase==CHASE else "To the office"]
		CALL:
			if time>.65 and kid.position.x>12.3:
				target = coat.position+Vector3.UP*.98
				items = ["E","Hold to call coat"]
				fill = (16.-kid.position.x)/3.75
		SAVE:
			if time>.45:
				target = kid.position+Vector3.UP*1.77
				if kid.position.x<20.42:
					items = ["E","Release to unpin"]
				elif progress<1:
					items = ["E","Hold to call coat"]
					fill = progress
				else:
					items = ["E","Keep pulling" if e else "Hold to pull"]
					fill = (22.-kid.position.x)/1.58
		CHOOSE:
			if time>3.55:
				target = sash.global_position-global_position
				items = ["E","Hold to lift","F","Hold to shut"]
				if progress>0 and e!=f: items = ["E","Lifting"] if e else ["F","Shutting"]
				fill = progress
		KNOCK:
			if time>2.1:
				target = office.position+Vector3(0,1.48,.38)
				items = ["E","Short knock","F","Long knock"]
				fill = taps/3.
		CLAP:
			if time>.4:
				target = (kid.position+doubles[0].position)*.5+Vector3.UP*1.7
				items = ["E","Clap"]
		DECIDE:
			if time>.55:
				target = whistle.global_position-global_position+Vector3.UP*.94
				items = ["E","Hold to call Kit","F","Hold to hand it over"]
				if progress>0: items = ["F","Handing over"] if give else ["E","Calling Kit"]
				fill = progress
		END:
			if time>1.2:
				prompt.present(dt,Vector2(640,716),["Enter","Replay","Esc","Stories"],0.)
				return
	var world := global_position+target
	var anchor := Vector2.ZERO
	if not items.is_empty() and not cam.is_position_behind(world):
		anchor = cam.unproject_position(world)
	if not get_viewport().get_visible_rect().has_point(anchor) or anchor==Vector2.ZERO:
		items.clear()
	prompt.present(dt,anchor,items,fill)
