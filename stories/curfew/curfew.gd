extends "res://shared/scripts/harbor_detail.gd"

const ENDINGS = [
	["BOTH OF US","Mom sets down two bowls. Under the table, another hand reaches for mine."],
	["WRONG HOUSE","At nine, the woman brings me a blanket. My name is sewn into the corner."],
	["LEFT OUTSIDE","Through the glass I watch myself take Dad’s chair."],
	["THE KITCHEN LIGHT","Mom lets me in through the kitchen. We eat in the dark, holding hands."]
]
const LIMIT := 90.0
@onready var player: CharacterBody3D = $Player
var layer := CanvasLayer.new()
var left := LIMIT
var state := -2
var raced := false
var traced := false
var call_pending := false
var invited := false
var tape := false
var caption: Label
var clock: Label
var action := preload("res://stories/lost_property/scripts/lost_prompt.gd").new()
var card: Label
var hint: Label
var dim := ColorRect.new()
var close_count := 0
var shutter_cooldown := 0.
var progress := 0
var director := preload("res://stories/curfew/story_director.gd").new()
var cinematic := false
var sound := preload("res://shared/scripts/harbor_audio.gd").new()
var keeper := preload("res://shared/scripts/keeper.gd").new()
var dialogue := preload("res://shared/scripts/keeper_dialogue.gd").new()
var speech:Label
var portrait:SubViewport

func setup_portrait() -> void:
	portrait = SubViewport.new()
	portrait.size = Vector2i(320,360)
	portrait.own_world_3d = true
	portrait.transparent_bg = true
	portrait.render_target_update_mode = SubViewport.UPDATE_DISABLED
	portrait.msaa_3d = Viewport.MSAA_2X
	add_child(portrait)
	var face := preload("res://shared/scripts/keeper.gd").new()
	portrait.add_child(face)
	face.rotation.y = 2.87
	face.animate(.016,Vector3.ZERO,true)
	var lens := Camera3D.new()
	portrait.add_child(lens)
	lens.position = Vector3(0,1.58,2.8)
	lens.look_at(Vector3(0,1.41,0))
	lens.fov = 25
	var key := DirectionalLight3D.new()
	portrait.add_child(key)
	key.rotation_degrees = Vector3(-28,35,0)
	key.light_energy = 1.8
	var view := TextureRect.new()
	speech.add_child(view)
	view.texture = portrait.get_texture()
	view.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	view.size = Vector2(160,180)
	view.position = Vector2(10,8)

func talk(page:String) -> void:
	dialogue.enter(page)
	var active := not page.is_empty()
	keeper.chatting = active
	player.set_physics_process(not active)
	player.set_process_unhandled_input(not active)
	speech.visible = active
	director.shop_word.text = ""
	if active: portrait.render_target_update_mode = SubViewport.UPDATE_ONCE
	action.dismiss()
	if active:
		speech.text = "MR. VALE"
		director.voice({"start":"voice_vale6","route":"voice_shoproute","copy":"voice_vale3","tape":"voice_vale4"}[page])
	else:
		director.voice("")
		update_story(0)

func label(x:int,y:int,w:int,h:int,size:int,center:=false) -> Label:
	var l := Label.new()
	layer.add_child(l)
	l.position = Vector2(x,y)
	l.size = Vector2(w,h)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if center: l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_constant_override("outline_size",7)
	l.add_theme_color_override("font_outline_color",Color("121629cc"))
	return l

func badge(l:Label) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("0b162dd9")
	style.border_color = Color("92a8c38c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	l.add_theme_stylebox_override("normal",style)
	l.add_theme_constant_override("outline_size",0)
	l.modulate = Color("fff3db")

var kitchen_hinge := Node3D.new()
var porch_guard := StaticBody3D.new()
var walkers:Array[CharacterBody3D] = []

func waterfront() -> void:
	super()
	# A recessed kitchen wing behind the blue gate.
	b(-3.45,1.53,-39.05,3.7,3.1,.18,"593e3a")
	b(-3.45,3.12,-37.8,4.1,.24,3.2,"28364a")
	b(-3.45,.01,-37.8,3.7,.06,2.8,"825944")
	for side in [-1,1]:
		b(-3.45+side*1.74,1.5,-37.8,.2,3,2.6,"496985")
		b(-3.45+side*1.33,1.5,-36.5,.98,3,.18,"517a96")
		b(-3.45+side*.86,1.28,-36.36,.12,2.56,.16,CREAM)
	b(-3.45,2.78,-36.5,1.8,.5,.18,"517a96")
	b(-3.45,2.58,-36.36,1.9,.14,.16,CREAM)
	sign_at(Vector3(-3.45,2.83,-36.38),"12   •   KITCHEN",.003)
	wall(Vector3(-3.45,1.5,-37.8),Vector3(3.7,3,2.7))
	light(Vector3(-3.45,2.27,-37.54),6,4)
	add_child(kitchen_hinge)
	kitchen_hinge.position = Vector3(-4.25,0,-36.42)
	var blocks := preload("res://shared/scripts/blocks.gd")
	blocks.box(kitchen_hinge,Vector3(.8,1.24,0),Vector3(1.6,2.48,.12),"23695e")
	for i in 3:
		blocks.box(kitchen_hinge,Vector3(.8,1.46+i*.29,.07),Vector3(1.26,.22,.04),"ffc875")
	blocks.box(kitchen_hinge,Vector3(1.4,1.08,.13),Vector3(.14,.14,.18),"eda948")
	# Overlap the ground beyond every landward boundary.
	b(0,-.53,15,150,.64,110,"304637")
	for side in [-1,1]:
		for j in 13:
			var z := -36.+j*7.
			var x:float = side*(25.+j%3*3.)
			ball(Vector3(x,-1,z),Vector3(15,12+j%5,18),"223d40")
			prop("Elm",Vector3(side*21.,0,z),j*.74,Vector3.ONE*1.65)
			ball(Vector3(side*j*4.,-1,48+j%3),Vector3(15,14+j%6,18),"254444")
			if j<6: prop("Elm",Vector3(side*(6+j*3),0,41),j*.65,Vector3.ONE*1.4)
		for z in [29,14,7,-10,-23,-36]:
			wall(Vector3(side*10.45,2,z),Vector3(.52,4,.52))
	wall(Vector3(6.1,.7,24),Vector3(.49,1.4,.53))

func _ready() -> void:
	super()
	sound.name = "HarborAudio"
	add_child(sound)
	for entry in entrances:
		var resident := preload("res://shared/scripts/resident.gd").new()
		resident.shopper = entry.shop
		add_child(resident)
		resident.configure(entry)
		# Queue beside the exit, not on the centerline of the doorway.
		if not entry.shop: resident.route[3] = entry.base*Vector3(1.18,.06,3.85)
		residents.append(resident)
		var body := CharacterBody3D.new()
		add_child(body)
		var collider := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = .34
		capsule.height = 1.68
		collider.shape = capsule
		collider.position.y = .97
		body.add_child(collider)
		body.position = resident.position
		walkers.append(body)
	wall(Vector3(8.8,.96,1.13),Vector3(.65,1.88,.65))
	add_child(porch_guard)
	porch_guard.position = Vector3(-9.65,.93,-35.21)
	var guard_shape := CollisionShape3D.new()
	var guard_box := BoxShape3D.new()
	guard_box.size = Vector3(.82,1.86,.72)
	guard_shape.shape = guard_box
	porch_guard.add_child(guard_shape)
	porch_guard.collision_layer = 0
	add_child(keeper)
	keeper.position = Vector3(-6.52,.055,20.93)
	keeper.visitor = player
	wall(keeper.position+Vector3.UP*.91,Vector3(.64,1.82,.64))
	add_child(layer)
	layer.add_child(dim)
	dim.color = Color("11132780")
	dim.size = Vector2(1280,720)
	card = label(0,165,1280,140,70,true)
	card.text = "IN THIS TOWN"
	hint = label(0,302,1280,265,22,true)
	caption = label(24,22,350,52,22)
	clock = label(1036,22,220,52,22,true)
	badge(caption)
	badge(clock)
	layer.add_child(action)
	speech = label(180,493,920,201,20,true)
	badge(speech)
	speech.get_theme_stylebox("normal").content_margin_left = 194
	speech.get_theme_stylebox("normal").content_margin_top = 30
	speech.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	speech.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	setup_portrait()
	speech.hide()
	add_child(director)
	director.setup(self)
	director.complete.connect(scene_done)
	if DisplayServer.get_name()!="headless": archive.load("user://stories.cfg")
	layer.add_child(menu)
	menu.selected.connect(menu_choice)
	library("home")

const Lost = preload("res://stories/lost_property/scripts/lost_property.gd")
var lost:Lost
const Jars = preload("res://stories/thursday_jars/scripts/jars.gd")
var jars:Jars
var menu := preload("res://shared/scripts/town_menu.gd").new()
var episode := 0
var archive := ConfigFile.new()

func library(page:String="stories",focus:int=0) -> void:
	director.voice("")
	state = -2
	freeze(true)
	director.score.stop()
	for item in [dim,card,hint]: item.hide()
	match page:
		"home": menu.show_page(page,["Select Story","Options","Quit"],focus)
		"options":
			var full := get_window().mode==Window.MODE_FULLSCREEN
			menu.show_page(page,["Sound     "+("Off" if sound.muted else "On"),"Fullscreen     "+("On" if full else "Off"),"Back"],focus)
		"stories":
			var found := archive.get_section_keys("curfew").size() if archive.has_section("curfew") else 0
			var logs := archive.get_section_keys("watch").size() if archive.has_section("watch") else 0
			var returns := archive.get_section_keys("lost").size() if archive.has_section("lost") else 0
			var count := archive.get_section_keys("jars").size() if archive.has_section("jars") else 0
			menu.show_page(page,["The Curfew     %d / 4"%found,"Night Watch     %d / 2"%logs,"Lost Property     %d / 2"%returns,"Thursday Jars     %d / 3"%count,"Back"],focus)

func menu_choice(i:int) -> void:
	match menu.page:
		"home":
			match i:
				0: library()
				1: library("options")
				2: get_tree().quit()
		"stories":
			if i==4: library("home")
			else:
				episode = i
				launch()
		"options":
			if i==2:
				library("home",1)
				return
			if i==0: toggle_audio()
			else:
				var win := get_window()
				win.mode = Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			library("options",i)

func toggle_audio() -> void:
	sound.toggle()
	director.sound.volume_db = -80. if sound.muted else -4.
	for channel in [director.source,director.score,director.fx,director.fx2]:
		channel.stream_paused = sound.muted

func record_lost(route:String) -> void:
	archive.set_value("lost",route,true)
	if DisplayServer.get_name()!="headless" and get_tree().get_script()==null: archive.save("user://stories.cfg")

func close_lost() -> void:
	lost.set_physics_process(false)
	lost.hide()
	lost.overlay.hide()
	lost.tone.stop()
	lost.dialogue.stop()
	lost.queue_free()
	lost = null
	player.get_node("Pivot/Arm/Camera").make_current()

func launch() -> void:
	if episode==3:
		state = -4
		menu.hide()
		jars = Jars.new()
		add_child(jars)
		jars.finished.connect(record_jars)
		return
	if episode==2:
		state = -3
		menu.hide()
		lost = Lost.new()
		add_child(lost)
		lost.finished.connect(record_lost)
		return
	begin(episode==0)
	if episode==1:
		director.score.stop()
		director.start("watch")

func scene_done(id:String) -> void:
	if episode==1:
		if id=="watch":
			library()
			return
		archive.set_value("watch",id,true)
		if DisplayServer.get_name()!="headless" and get_tree().get_script()==null: archive.save("user://stories.cfg")
		state = 4
		freeze(true)
		card.text = "DEAD AIR" if id=="turn" else "TAPE 09"
		hint.text = ("At dawn, Vale finds the lamp still turning. The chair is empty." if id=="turn" else "At 8:53, a phone rings outside Night Mart.")+"\n\nEnter    Replay          Esc    Stories"
		return
	if id=="barrier" and director.index==director.SCENES.barrier.size():
		call_pending = true
	if id=="end3":
		invited = true
		raced = true
		director.crossed = true
		kitchen_hinge.rotation.y = .35
		state = -1
		freeze(false)
		left = maxf(left,12.)
		director.twin.position = Vector3(-9.65,.02,-35.21)
		if player.position.distance_to(porch_guard.position-Vector3.UP*.93)<.95:
			player.position.z = -34.
			player.reset_physics_interpolation()
		porch_guard.collision_layer = 1
		director.twin.show()
		return
	if id=="entry": reveal(3)
	elif id.begins_with("end"): reveal(state)
	else: update_story(0.)

func freeze(value:bool) -> void:
	player.set_physics_process(not value)
	player.set_process_unhandled_input(not value)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED
	for item in [dim,card,hint]: item.visible = value
	action.dismiss()
	for item in [caption,clock]: item.hide()

func begin(with_story:=false) -> void:
	hint.position.y = 302
	menu.hide()
	director.stop(false)
	director.twin.hide()
	director.voice("")
	raced = false
	traced = false
	call_pending = false
	invited = false
	porch_guard.collision_layer = 0
	director.crossed = false
	director.live_feed = false
	director.score.stop()
	cinematic = with_story
	dialogue.reset()
	keeper.chatting = false
	speech.hide()
	sound.reset()
	kitchen_hinge.rotation.y = 0.
	for i in residents.size():
		residents[i].restart()
		walkers[i].position = residents[i].position
	for door in entrances:
		door.hinge.rotation.y = 0
		door.open = false
	player.reset()
	player.position.z = 28
	player.reset_physics_interpolation()
	state = -1
	left = LIMIT
	tape = false
	progress = 0
	close_count = 0
	shutter_cooldown = 0.
	for pane in windows: pane.show()
	freeze(false)
	update_story(0)
	if cinematic: director.start("opening")

func finish(which:int) -> void:
	state = which
	if cinematic:
		director.start("end"+str(which))
		return
	reveal(which)

func reveal(which:int) -> void:
	if not cinematic and not sound.muted and AudioServer.get_driver_name()!="Dummy":
		if which==2: sound.toll.play()
		else: sound.click()
	state = which
	freeze(true)
	archive.set_value("curfew",str(which),true)
	if DisplayServer.get_name()!="headless" and get_tree().get_script()==null: archive.save("user://stories.cfg")
	card.text = ENDINGS[which][0]
	hint.text = ENDINGS[which][1]+"\n\nEnter    Replay          Esc    Stories"

	if cinematic:
		hint.text = "Enter    Replay          Esc    Stories"

func nearby() -> String:
	var p := player.position
	if invited:
		if p.distance_to(Vector3(-3.45,0,-35.9))<1.95: return "Enter kitchen"
		if p.distance_to(Vector3(-9.65,0,-35.5))<2.8: return "Knock twice, then once"
		return ""
	if p.distance_to(keeper.position)<3 and player.is_on_floor() and dialogue.next_page(tape)!="": return "Talk to Mr. Vale"
	if p.distance_to(Vector3(9.5,0,0)) < 2.75: return "Accept shelter"
	if p.distance_to(Vector3(0,0,-35.5)) < 2.8 or p.distance_to(Vector3(-9.65,0,-35.5)) < 2.2: return "Play the tape    /    F   Knock instead" if tape else "Knock twice, then once"
	if not tape and p.distance_to(Vector3(-6,0,-16)) < 2.65: return "Take relay tape"
	return ""

func interact() -> void:
	match nearby():
		"Enter kitchen":
			state = 3
			director.start("entry")
		"Talk to Mr. Vale": talk(dialogue.next_page(tape))
		"Accept shelter":
			if cinematic: director.start("shelter")
			else: finish(1)
		"Knock twice, then once", "Play the tape    /    F   Knock instead": finish(3 if tape and not invited else 0)
		"Take relay tape":
			director.play_fx("sfx_tape",-11.,true,0.02)
			tape = true
			if cinematic: director.start("relay")

func record_jars(route:String) -> void:
	archive.set_value("jars",route,true)
	if DisplayServer.get_name()!="headless" and get_tree().get_script()==null: archive.save("user://stories.cfg")

func _input(event:InputEvent) -> void:
	if state==-4:
		if event is InputEventKey and event.pressed and not event.echo:
			if event.keycode in [KEY_ESCAPE,KEY_R] or (event.keycode==KEY_ENTER and jars.done):
				remove_child(jars)
				jars.queue_free()
				jars = null
				player.get_node("Pivot/Arm/Camera").make_current()
				if event.keycode==KEY_ESCAPE: library("stories",3)
				else: launch()
			elif event.keycode==KEY_M:
				toggle_audio()
				jars.mute(sound.muted)
			else: jars.press(event.keycode)
		return
	if state==-3:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE:
					close_lost()
					library("stories",2)
				KEY_R, KEY_ENTER:
					if event.keycode==KEY_R or lost.phase==Lost.END:
						close_lost()
						launch()
				KEY_M:
					toggle_audio()
					lost.muted = sound.muted
					lost.hit.stream_paused = sound.muted
		return
	if state==-2:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_M:
			toggle_audio()
			if menu.page=="options": library("options",menu.cursor)
		else: menu.navigate(event)
		return
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_M:
		toggle_audio()
		return
	if event.keycode==KEY_ESCAPE and not director.active and dialogue.current.is_empty():
		library()
		return
	if director.active:
		get_viewport().set_input_as_handled()
		if director.choosing and event.keycode in [KEY_1,KEY_2]:
			director.choose(event.keycode==KEY_1)
			return
		match event.keycode:
			KEY_E:
				if not director.choosing: director.advance()
			KEY_ESCAPE:
				director.stop(false)
				library()
			KEY_SPACE:
				if director.current=="end3" and director.index<=3: return
				if director.current in ["relay","end0"] and director.signal_game.visible: return
				director.stop()
			KEY_R: launch()
		return
	if dialogue.current!="" and event.keycode!=KEY_R:
		var page := dialogue.choice(event.keycode)
		if page!=dialogue.current: talk(page)
		get_viewport().set_input_as_handled()
		return
	match event.keycode:
		KEY_ENTER:
			if state != -1: launch()
		KEY_R:
			if state == -1:
				begin(cinematic)
			get_viewport().set_input_as_handled()
		KEY_E:
			if state == -1: interact()
		KEY_F:
			if state==-1 and tape and nearby().begins_with("Play the tape"): finish(0)
		KEY_L:
			if state != -1: get_tree().change_scene_to_file("res://scenes/GameplayLab.tscn")

func _physics_process(dt:float) -> void:
	if state == -1 and not director.active and dialogue.current.is_empty():
		update_story(dt)
		if cinematic and state==-1 and call_pending and player.position.z<1. and player.is_on_floor() and nearby().is_empty():
			call_pending = false
			if not tape: director.start("trace")
		elif cinematic and state==-1 and not director.crossed and player.position.z<9 and player.is_on_floor():
			director.crossed = true
			director.start("barrier")
		elif cinematic and state==-1 and not raced and player.position.z < -21.:
			raced = true
			director.start("race")

func update_story(dt:float) -> void:
	left = maxf(0,left-dt)
	if left <= 0:
		clock.text = "9:00:00 PM"
		finish(2)
		return
	var t := 1-left/LIMIT
	if dt>0:
		shutter_cooldown = maxf(0.,shutter_cooldown-dt)
		for i in residents.size():
			var actor := residents[i]
			var next:int = actor.index
			actor.tick(dt,player.position)
			var body := walkers[i]
			if body.move_and_collide(actor.position-body.position):
				actor.index = next
				actor.done = false
			actor.position = body.position
	update_doors(player.position,dt)
	sound.tick(dt,player,left)
	lighting(lerpf(.93,1.,t))
	var z := player.position.z
	if z < 14: progress = maxi(progress,1)
	if z < -6.5: progress = 2
	var count := int(maxf(t,(28-z)/76)*windows.size())
	while close_count < mini(count,windows.size()):
		var pane_index := windows.size()-1-close_count
		if windows[pane_index] not in [lookout,kitchen]:
			windows[pane_index].hide()
			if dt>0 and shutter_cooldown<=0.:
				director.play_fx("sfx_shutter",-17.,true,0.06)
				shutter_cooldown = .55
		close_count += 1
	clock.text = "8:%02d:%02d PM" % [53+int(420*t)/60,int(420*t)%60]
	clock.modulate = Color("ff846b") if left < 15 else Color("ffe6b1")

func _process(dt:float) -> void:
	super(dt)
	if state!=-1 or director.active:
		action.dismiss()
		return
	var target := keeper.global_position+Vector3.UP*2.12
	var items := PackedStringArray()
	var camera := get_viewport().get_camera_3d()
	if dialogue.current!="":
		items = dialogue.replies()
		# Dialogue locks orbit. Use Vale's portrait if the player approached facing away.
		if camera.is_position_behind(target) or not Rect2(0,0,1280,460).has_point(camera.unproject_position(target)):
			action.present(dt,speech.position+Vector2(460,-6),items,0.)
			return
	else:
		match nearby():
			"":
				if player.is_on_floor() and absf(player.position.x+8.5)<1.65 and player.position.z>-6 and player.position.z<-2.8:
					target = Vector3(-8.5,1.12,-6)
					items = ["Space","Jump"]
			"Enter kitchen":
				target = Vector3(-3.45,2.38,-36.28)
				items = ["E","Enter kitchen"]
			"Talk to Mr. Vale": items = ["E","Talk to Vale"]
			"Accept shelter":
				target = Vector3(10.84,2.5,0)
				items = ["E","Hear her out"]
			"Take relay tape":
				target = Vector3(-6,2.4,-16)
				items = ["E","Tune relay"]
			"Knock twice, then once", "Play the tape    /    F   Knock instead":
				target = Vector3(-9.65,2.48,-35.93) if player.position.x < -5 else Vector3(0,1.98,-35.5)
				items = ["E","Play tape","F","Knock"] if tape and not invited else ["E","Knock"]
	action.track(dt,camera,target,items)
