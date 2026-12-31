extends "res://stories/thursday_jars/scripts/locations.gd"

var scene_id := ""
var trust := false
var doorbell := false
var full := false
var marble_found := false
var ledger := false
var rescued := false
var surrendered := false
var elapsed := 0.
var duration := 0.
var subtitle := ""
var scene_sound := false
var stream_bits:Array[MeshInstance3D] = []
var mouths:Dictionary[Hero,Node3D] = {}
var coin:MeshInstance3D
var bell:Node3D
var blossoms:Array[Node3D] = []
var stars:Node3D
var lanterns:Array[OmniLight3D] = []

func dress_set() -> void:
	for h:Hero in [leo,milo,mom,driver,mirror,neighbors[0],neighbors[1],neighbors[2]]:
		for child in h.head.get_children():
			if child is MeshInstance3D and absf(child.position.y+.149)<.002 and absf(child.position.x)<.04:
				child.hide()
		var mouth := Node3D.new()
		h.head.add_child(mouth)
		mouth.position = Vector3(0,-.15,-.289)
		mouths[h] = mouth
		for side in [-1,1]:
			leo.band(mouth,Vector3.ZERO,Vector3(.061*side,.027,0),.016,h.DARK)
		leo.oval(mouth,Vector3.ZERO,Vector3(.09,.065,.012),h.DARK).hide()
	# Milo's knitted cap and the driver's bell read even in silhouette.
	leo.box(milo.head,Vector3(0,.215,-.015),Vector3(.79,.125,.74),.055,"da692c")
	leo.oval(milo.head,Vector3(0,.61,0),Vector3.ONE*.21,"ffcb58")
	bell = Node3D.new()
	driver.arms[0].add_child(bell)
	bell.position = Vector3(0,-.68,-.08)
	var brass := CylinderMesh.new()
	brass.top_radius = .055
	brass.bottom_radius = .15
	brass.height = .2
	leo.piece(bell,Vector3.ZERO,brass,"edaa32")
	leo.oval(bell,Vector3.DOWN*.11,Vector3.ONE*.082,"603d24")
	coin = leo.oval(self,Vector3.ZERO,Vector3(.22,.22,.038),"ffca49")
	coin.hide()
	for i in 18:
		var bit := leo.oval(self,Vector3.ZERO,Vector3.ONE*.1,"ffffff")
		stream_bits.append(bit)
		bit.hide()
	build_locations()
	for i in [1,2,3]:
		var px:float = [1,8,13,20,27,32][i]
		for k in range(-5,6):
			var strip := box(street,Vector3(px+k*.32,3.62,-1.93),Vector3(.32,.14,1.56),"fff0c3" if k%2==0 else ["b94333","713d91","317861","168989","315875","9b4333"][i])
			strip.rotation.x = .26
			leo.oval(street,Vector3(px+k*.32,3.4,-1.18),Vector3(.33,.32,.13),"ffe7b0" if k%2==0 else "ce5538")
		var light := OmniLight3D.new()
		street.add_child(light)
		light.position = Vector3(px,2.8,-.62)
		light.light_color = Color("ffb464")
		light.omni_range = 4.
		lanterns.append(light)
		for side in [-1,1]:
			var pot := Vector3(px+1.77*side,.23,-1.61)
			leo.box(street,pot,Vector3(.54,.47,.53),.07,"9b503d")
			for j in 4:
				var stem := Node3D.new()
				street.add_child(stem)
				stem.position = pot+Vector3(.1*j-.15,.19,0)
				blossoms.append(stem)
				leo.band(stem,Vector3.ZERO,Vector3(.04,.33+.08*sin(j),0),.038,"357454")
				leo.oval(stem,Vector3(.04,.33+.08*sin(j),0),Vector3.ONE*.16,"ffbf4d" if j%2 else "ff7760")
	stars = Node3D.new()
	add_child(stars)
	box(stars,Vector3(60,6,-16),Vector3(175,42,.2),"101939")
	for i in 108:
		leo.oval(stars,Vector3(i*1.32-8,3.+sin(i*13.)*5,-15.7),Vector3.ONE*(.04+.051*absf(sin(i))),"e4eeff")
	leo.oval(stars,Vector3(118,6,-15),Vector3(3,3,.24),"fff1bf")
	# Visible connection from the collection vat to the foghorn.
	leo.band(pier,Vector3(2.5,2.6,-2),Vector3(2.5,4,-2),.27,"374563")
	leo.band(pier,Vector3(2.5,4,-2),Vector3(4,4,-2),.27,"374563")
	for i in 9:
		box(pier,Vector3(i*3-12,.5,-2.85),Vector3(.26,1.22,.27),"613a32")
		box(pier,Vector3(i*3-12,1.15,-2.85),Vector3(.3,.14,.31),"f0c380")

func expression(h:Hero, mood:float, speaking:=false) -> void:
	var mouth := mouths[h]
	mouth.rotation.z = PI if mood<0 else 0.
	mouth.scale.y = maxf(.18,absf(mood))
	var talking := speaking and sin(elapsed*23.)>-.25
	mouth.get_child(2).visible = talking
	mouth.get_child(0).visible = not talking
	mouth.get_child(1).visible = not talking
	for i in 2:
		h.brows[i].rotation.z = (2*i-1)*mood*.25

func trail(a:Vector3,b:Vector3,f:float,color:String) -> void:
	for i in stream_bits.size():
		var k := f*1.54-i*.032
		var dot := stream_bits[i]
		dot.visible = k>0 and k<1
		if not dot.visible: continue
		dot.position = a.lerp(b,k)+Vector3(.09*cos(i+elapsed*7),.28+.12*sin(i+elapsed*8),.1*sin(i))*sin(k*PI)
		dot.scale = Vector3.ONE*(.045+.08*sin(k*PI))
		dot.material_override = leo.paint(color)

func live_set(time:float,dt:float) -> void:
	stars.visible = night
	for light in lanterns: light.light_energy = 1.65 if night else .12
	for i in blossoms.size(): blossoms[i].rotation.z = .13*sin(time*2+i*.43)
	for h:Hero in neighbors:
		h.animate(dt,Vector3.ZERO,true)
		h.head.rotation.y += clampf((leo.position.x-h.position.x)*.21,-.6,.6)
	for h in mouths:
		expression(h,.1 if night else .85)
		if night and h!=leo and h!=driver:
			for eye in h.eyes: eye.scale.y *= .5
	expression(leo,-.65 if night else .45)
	for dot in stream_bits: dot.hide()
	coin.hide()

func scene(id:String,seconds:float) -> void:
	scene_id = id
	duration = seconds
	elapsed = 0.
	scene_sound = false
	subtitle = ""

func spill_pose(seconds:float) -> void:
	mirror.hide()
	leo.position = Vector3(69,0,.54)
	leo.rotation.y = -PI/2
	milo.show()
	milo.position = Vector3(71.06,0,.49)
	milo.rotation.y = PI
	crates.position.x = 3.7
	var loose := loose_jar
	loose.show()
	loose.position = Vector3(-3.7,.35+absf(cos(seconds*PI))*1.11,.7)
	loose.rotation.z = .25*sin(seconds*TAU)
	frame(70,1.,5.1)

func direct(dt:float,time:float) -> bool:
	elapsed = minf(duration,elapsed+dt)
	var u := elapsed/duration
	var f := smoothstep(0.,1.,u)
	subtitle = ""
	wave.hide()
	marble.hide()
	frame(leo.position.x,1.2,4.)
	var close := false
	match scene_id:
		"dare","paper","switched","won","test_friend","plan","meet_vale","records","board","options":
			leo.hide()
			match scene_id:
				"dare":
					if u<.45:
						frame(5.5,1.32,3.16-.58*f)
						subtitle = "Milo: Bet Pike would recognize his own temper?"
					else:
						frame(8.+5.*smoothstep(.52,.93,u),1.27,3.35,-.63)
						subtitle = "Milo: Swap Finch’s label with his. Let’s find out."
				"paper":
					frame(8.,.92,2.78,-.71)
					subtitle = "Leo: Got Finch’s. Pike’s is on the bakery porch."
				"switched":
					frame(13.,.96,2.95,-.64)
					subtitle = "Milo: Ring the bell! They’ll open each other’s jars."
				"won":
					frame(18.66,1.1,3.6-f)
					marble.show()
					marble.position = Vector3(18.6,1.05,.1)
					subtitle = "Milo: We’re even! Keep the quarter. This marble’s my lucky one."
				"test_friend":
					close = elapsed>.52
					if elapsed<3.4:
						frame(21.51,1.58,6.6-.87*f)
						trail(Vector3(22.74,1.33,-.12),Vector3(20.84,1.42,-.77),fmod(elapsed,1.14)/1.14,"aa76ff")
						subtitle = "Leo: So that’s how he got Milo. One ring, and he couldn’t say no."
					else:
						frame(24.,1.35,4.3-1.42*f)
						subtitle = "Leo: He never turns down a rematch. I’ll try that." if trust else "Leo: He didn’t even ask for his money. I’ll try paying him."
				"plan":
					if elapsed<3.:
						frame(24.,1.62,4.7,-.4)
						subtitle = "Leo: He’s guarding the truck. I need him away from Milo."
					elif elapsed<6.:
						frame(13,1.4,3.96,-.47)
						subtitle = "Leo: Pike’s temper would bring him running." if not doorbell else "Leo: I could open Pike’s jar or slip through Finch’s gate."
					else:
						frame(1.,.8,2.73,-.37)
						subtitle = "Leo: Dad’s wrench is back home. It grips hot lids."
				"meet_vale","records":
					frame(27,1.6,4.5-.8*f,-.85)
					if scene_id=="meet_vale":
						subtitle = "Vale: Get inside, Leo. Watch from the window." if u<.52 else "Vale: When he rings that bell, cover your ears."
					else:
						subtitle = "Vale: The driver took Milo’s fear. It’s in the truck." if u<.52 else "Vale: Ask me about his collar. My ledger explains the cab."
				"board":
					street.show()
					cargo.hide()
					truck.show()
					mirror.hide()
					milo.show()
					milo.position = Vector3(27.+2*f,1.45*f,.18)
					milo.rotation.y = -PI/2
					frame(27.6+f,1.63,5.2-.7*f)
					subtitle = "Leo: Milo’s getting in. I can hide behind those crates."
				"options":
					pier.show()
					cargo.hide()
					street.hide()
					truck.show()
					truck.position = Vector3(104,0,-1.2)
					driver.show()
					if elapsed<3.3:
						frame(110,1.97,3.8-.6*f)
						subtitle = "Leo: If I open his jar, the horn could give everyone their feelings back."
					elif elapsed<5.3 and full:
						frame(105,1.87,5.6)
						subtitle = "Leo: Or trade places with him. Forever."
					else:
						frame(113,2.52,8.,-.9,-.19)
						subtitle = "Driver: Give me your fear. You won’t hurt anymore."
		"quit_game":
			leo.hide()
			frame(19,1.42,3.7,-.28)
			subtitle = "Milo: Fine, pay me later. Let’s see what Vale saw."
		"separated":
			leo.hide()
			milo.position = Vector3(19+1.35*f,0,.2)
			if elapsed<3.3:
				frame(19.5,1.35,3.9-f)
				subtitle = "Milo: I’m going home. Two taps on the lamp at eleven?"
				close = elapsed>.9
			else:
				frame(18,1.8,5.68-1.33*f)
				night = true
				milo.hide()
				subtitle = "Leo: I waited fifteen minutes. He never tapped back."
		"loading":
			leo.hide()
			frame(27.6+1.3*f,1.44,4.9-f)
			subtitle = "Leo: There’s the hose from Milo’s porch. Where does it go?"
		"home":
			leo.hide()
			frame(19.43,1.42,3.84-.9*f,-.76)
			subtitle = "Mom: I burned breakfast again." if u<.45 else "Mom: Leave the lid off. I want to laugh about it."
		"round":
			frame(leo.position.x,1.74,5.3-f)
			subtitle = "Leo: One more street, I told myself. Then another."
		"ramp":
			leo.position = Vector3(19.+2*f,1.48*f,.55)
			frame(20,1.58,5.6-f)
			subtitle = "Leo: I could hear a marble tapping. It meant nothing to me."
			close = u>.6
		"quarter":
			leo.position = Vector3(0,0,.53)
			leo.rotation.y = PI
			leo.visible = elapsed>=3.4 and (elapsed<6.6 or elapsed>=10.)
			bottle.get_child(3).hide()
			coin.show()
			var take := smoothstep(1.55,3.18,elapsed)
			coin.position = Vector3(lerpf(.04,2.06,take),1.09+.37*sin(take*PI),-.76)
			coin.rotation.y = .36*sin(take*TAU)
			close = elapsed>3.15
			if elapsed<3.4:
				frame(coin.position.x,1.29,2.15+.85*take,-.72)
				subtitle = "Mom: I’ll take this quarter for the Thursday driver."
			elif elapsed<6.6:
				frame(.06,1.36,2.32-.38*smoothstep(3.4,6.6,elapsed),.56)
				subtitle = "Leo: You promised! I washed every dish to pay Milo back!"
			elif elapsed<10.:
				frame(1.54,1.47,3.3-.46*smoothstep(6.6,10.,elapsed),-.73)
				subtitle = "Mom: I promised? Honey, breathe it into the jar. It’ll stop hurting."
			elif elapsed<13.:
				frame(.21,1.28,2.53,.58)
				subtitle = "Leo: What if I forget my promise, too?"
			else:
				var pull := smoothstep(13.,16.,elapsed)
				frame(lerpf(.36,.55,pull),lerpf(.99,1.21,pull),lerpf(1.94,3.7,pull),lerpf(.71,0.,pull))
				subtitle = "Leo: She only listens for two clicks. I could fake them."
		"bottled","pretend":
			var sealed := scene_id=="bottled"
			leo.visible = elapsed<3.4
			bottle.get_child(3).visible = sealed
			bottle.get_child(1).position.y = .26+.065*absf(sin(elapsed*16))*maxf(0.,1.-elapsed*2)
			coin.show()
			coin.position = Vector3(2.06,1.09,-.76)
			if elapsed<3.4:
				frame(.2,1.2,2.6-.42*f,.59)
				subtitle = "Leo: That’s better. Wait… who was the quarter for?" if sealed else "Leo: Two clicks. Still mad. Still owe Milo a quarter."
			else:
				frame(1.44-.7*smoothstep(4.,7.,elapsed),1.46,3.85-.86*f,-.72)
				subtitle = "Mom: I forgot too. Open my jar. Maybe it’ll come back." if sealed else "Mom: Milo? Oh, I know I promised something. Open mine."
		"lesson":
			leo.hide()
			frame(.54,1.36,2.45-.66*f,-.9)
			var turn := smoothstep(.05,.52,u)
			jars[4].get_child(2).position.x = -.16*turn
			jars[4].get_child(1).position.y = .26+.06*turn
			if u>.53:
				wave.show()
				wave.position = Vector3(.54,1.5,-.65)
				wave.scale = Vector3.ONE*(.24+.18*sin(elapsed*8))
				wave.material_override = leo.paint("ff3526")
			subtitle = "Mom: Hold the lid while it’s cool. Let’s see what I forgot." if u<.53 else "Mom: Red means it’s hot. Let go!"
			close = u>.53
		"temper":
			leo.hide()
			var jar_node := jars[4]
			jar_node.get_child(1).position.y = .26+.44*sin(PI*minf(1,u*2))
			jar_node.get_child(2).position.x = 0
			jar_node.get_child(3).hide()
			trail(Vector3(.54,1.4,-.9),Vector3(1.7,1.54,-.62),u*1.85,"ff542d")
			frame(.93,1.39,3.4-f,-.78) if u<.45 else frame(1.68,1.59,2.3-.4*f,-.65)
			coin.show()
			var back := smoothstep(.49,.92,u)
			coin.position = Vector3(lerpf(2.06,.04,back),1.09+.26*sin(back*PI),-.76)
			if u>.45:
				frame(1.56-1.18*back,1.38,3.55,-.68)
				subtitle = "Mom: You did wash every dish! Here. Go pay Milo back."
		"friend","refusal","debt","even":
			leo.hide()
			var lost := scene_id=="refusal"
			var mx := milo.position.x
			var start := Vector3(mx-.47,1.13,milo.position.z+.68)
			coin.show()
			coin.position = Vector3(mx-.85,1.07,.35)
			coin.rotation.y = sin(elapsed*4)*.65
			marble.show()
			marble.position = start
			if lost:
				marble.position.y = lerpf(1.02,.1,smoothstep(.15,.42,u))+.17*absf(sin(u*23))*maxf(0.,1.-u*1.5)
				marble.position.x -= f*.52
				coin.position.x += f*.3
				subtitle = ("Leo: Double or nothing, Milo?" if trust else "Leo: Milo? Here’s your quarter.") if u<.38 else "Leo: Nothing. Not even a look."
				if u>.61: subtitle = "Leo: Opening Mom’s jar brought her back. I’ll try his."
				marble.visible = trust
				frame(mx-.48,1.29,3.6-f) if u<.5 else frame(mx,1.34,2.34-f*.55,milo.position.z)
				close = u>.27
			else:
				marble.position.x -= .18*absf(sin(elapsed*5))
				frame(mx-.46,1.08,2.05-.22*f) if u<.29 else frame(mx-.22,1.32,3.15-f,milo.position.z)
				subtitle = "Milo: If I bottle my anger, how will I remember" if u<.235 else "Milo: …that you still owe me a quarter?"
				if u>.48: subtitle = "Milo: One last game? Hit three and we’re even."
				if u>.74: subtitle = "Milo: Then come to Night Mart. Vale says the truck’s early."
				if scene_id=="debt":
					coin.position.x += .51*f
					subtitle = "Leo: That quarter I owe you. Finally." if u<.48 else "Milo: About time. I missed being mad at you."
				if scene_id=="even":
					coin.hide()
					subtitle = "Milo: You kept my lucky marble!" if marble_found else "Milo: You still have that quarter?"
					if u>.51: subtitle = "Milo: Keep it. You beat me fair and square."
				close = u>.16
		"marbles":
			leo.hide()
			frame(18,.88,3.4)
			marble.show()
			marble.position = Vector3(18,.3+absf(cos(elapsed*PI))*1.4,.3)
			subtitle = "Milo: Hit it at the bottom. Three times and we’re even."
			close = elapsed>.48
		"drain":
			leo.hide()
			truck.show()
			truck.position = Vector3(30,0,-1.2)
			driver.hide()
			for i in 4:
				var j := jars[5+i]
				var k := clampf((u-.08*i)*1.9,0.,1.)
				j.get_child(1).position.y = .26+.28*sin(k*PI)
				j.get_child(3).visible = k<.46
			trail(Vector3(20,1.46,-.9),Vector3(29,2,-.32),clampf((u-.12)*1.2,0.,1.),"bb78ff")
			jars[12].get_child(3).visible = u>.67
			var follow := smoothstep(.26,.82,u)
			frame(20+9*follow,1.52,3.7+3*sin(follow*PI),-.45)
			subtitle = "Leo: The hose is draining them into the truck!" if u>.36 else "Leo: Just a little twist…"
			close = u>.18
		"decoy","prank","gate","wrench","keepsake","ledger","caught","frost","bell":
			leo.hide()
			var focus := leo.position.x
			match scene_id:
				"decoy":
					focus = lerpf(13.,driver.position.x,smoothstep(.34,.73,u))
					trail(Vector3(13,1.3,-1),Vector3(13,1.52,-1.35),u*2,"ff5027")
					subtitle = "Pike: WHO put cheese in my oven?!" if u<.49 else "Leo: He’s coming! Now I can get to Vale."
					driver.position.x = 24.-7.*smoothstep(.47,1.,u)
				"prank":
					focus = lerpf(8.,13.,smoothstep(.32,.65,u))
					subtitle = "Finch: Why am I furious about BREAD?" if u<.42 else "Pike: Who dropped my groceries?!"
					if u>.71: subtitle = "Finch: I’ll leave the gate open. Bring my cheese back!"
				"gate":
					focus = 9.
					subtitle = "Finch: Through my garden, Leo! It opens into Vale’s shop."
				"wrench":
					focus = 1.
					subtitle = "Leo: Dad’s wrench. I can hold a hot lid longer."
				"keepsake":
					focus = 20.
					marble.show()
					marble.position = Vector3(20,.14+.92*f,.71)
					subtitle = "Leo: His lucky marble. Maybe he’ll remember this."
				"ledger":
					truck.hide()
					focus = 27.
					subtitle = "Vale: A full jar in the cab buys the driver’s freedom." if u<.54 else "Vale: Whoever puts it there takes his place."
					if u<.44: focus = 26.38
				"caught":
					focus = lerpf(24.,13.,smoothstep(.1,.74,u))
					subtitle = "Leo: I need him looking the other way. Pike’s red jar!"
				"frost":
					focus = driver.position.x
					if u<.5: focus = 27.
					subtitle = "Vale: See the frost when his bell rings?" if u<.5 else "Vale: That’s a jar under his collar."
				"bell":
					subtitle = "Leo: One ring. A whole family went quiet."
			frame(focus,1.36,4.3-.75*f,-.65)
			close = u>.42
		"spill","saved","broken":
			spill_pose(elapsed if scene_id=="spill" else .5)
			if scene_id=="spill":
				subtitle = "Leo: Milo’s fear! I can catch it when it lands."
			elif scene_id=="saved":
				loose_jar.position.y += f*.62
				loose_jar.get_child(3).visible = u<.43
				trail(Vector3(70,1.,.7),Vector3(71.06,1.36,.86),f,"ae76ff")
				subtitle = "Milo: I’m scared, Leo. I want to go home."
			else:
				loose_jar.hide()
				trail(Vector3(70,.22,.7),Vector3(68,2.2,-2.),f,"ae76ff")
				subtitle = "Leo: The hose got it. I’ll have to open the main jar."
		"brace":
			leo.visible = u<.58
			cargo.show()
			street.hide()
			truck.hide()
			driver.hide()
			leo.position = Vector3(69,0,.75)
			mirror.visible = u>.58
			crates.position.x = -.82*sin(minf(1,u/.58)*PI)
			frame(70,1.5,6.7) if u<.58 else frame(70,2.87,3.65,-1.48)
			subtitle = "Leo: Hold the crates steady or he’ll hear them." if u<.58 else "Leo: When he checks the mirror, I let go."
			close = u>.58
		"crack":
			frame(110,1.98,2.5-.52*f,-.08)
			leo.hide()
			trail(Vector3(110,2.,.02),Vector3(111.8,2.63,-1),f,"edffff")
			subtitle = "Leo: The seal’s breaking. I can hear them inside!"
		"remember","assist","awake","release","inherit","quiet":
			pier.show()
			street.hide()
			cargo.hide()
			driver.show()
			driver.position = Vector3(110,0,-.65)
			leo.show()
			leo.rotation.y = PI
			leo.position = Vector3(109.24,0,.53)
			match scene_id:
				"remember":
					leo.hide()
					frame(110,1.93,2.85-.67*f,-.1)
					subtitle = "Leo: Same seal as Mom’s. Hold it while it’s cool." if u<.55 else "Leo: Hands off when it flashes red."
				"assist","awake":
					marble.visible = scene_id=="assist"
					marble.position = Vector3(109.5+1.24*f,.16+sin(u*PI)*.54,.61)
					milo.position.x = 110.9
					frame(110.6,.4+f,2.8)
					subtitle = "Milo: Leo? I’ll help you hold it. I’ve got you." if u>.36 else ""
				"release":
					lid.get_child(1).position.y = .26+1.5*f
					lid.get_child(3).hide()
					trail(Vector3(110,1.94,-.1),Vector3(112.5,4,-2),u*1.6,"edffff")
					frame(110,1.9,2.6+f*3) if u<.48 else frame(112,2.45,10.,-1,-.18)
					wave.show()
					wave.position = Vector3(114,3.9,-1)
					wave.scale = Vector3.ONE*(.2+12*smoothstep(.48,1.,u))
					wave.material_override = leo.paint("ffcf64")
					subtitle = "Leo: The horn blew every feeling back home." if u>.38 else ""
					if u>.71: subtitle = "Milo: Let’s find your mom. I can hear her laughing!"
				"inherit":
					leo.position.x = 105
					cap_hat.visible = u>.48
					driver.visible = u<.48
					frame(105,1.45,4.6-2*f,.55)
					subtitle = "Leo: He was free. Now I had to collect the jars." if ledger else "Leo: The truck took my jar. Then it put me in his seat."
					if u>.6: subtitle = "Driver: Ring the bell at a lit porch. They’ll come to you."
				"quiet":
					frame(109.28,1.41,3.2-1.15*f,.55)
					trail(Vector3(109.24,1.46,.85),Vector3(110,1.94,-.1),u,"ffcb51")
					subtitle = "Leo: I gave him my fear. Even running seemed silly." if surrendered else "Leo: The horn sounded. I forgot why I wanted to run."
					if u>.6: subtitle = "Driver: Follow the others. The ramp is waiting."
			close = u>.4
	render(dt,time,0.)
	match scene_id:
		"test_friend":
			driver.arms[0].rotation.x = 1.13+.39*sin(elapsed*8)
			expression(milo,0.)
		"home":
			mom.arms[1].rotation.x = 1.35
			expression(mom,1.,true)
		"separated":
			milo.arms[1].rotation.x = 1.5+.41*sin(elapsed*7)
			expression(milo,.84,true)
		"meet_vale","records","ledger","frost":
			neighbors[2].arms[0].rotation.x = 1.24+.15*sin(elapsed*5)
			expression(neighbors[2],-.87,true)
		"dare","switched","won":
			milo.arms[0].rotation.x = 1.3
			expression(milo,1.,true)
		"gate":
			neighbors[0].arms[1].rotation.x = 1.88
			expression(neighbors[0],-.55,true)
		"friend","debt","refusal","even":
			milo.arms[1].rotation.x = 1.3 if scene_id!="refusal" else 1.3*(1.-f)
			milo.head.rotation.y = -.34 if scene_id!="refusal" else f*.87
			expression(milo,.95 if scene_id!="refusal" else 0.,scene_id!="refusal")
		"quarter","bottled","pretend":
			var before := scene_id=="quarter"
			var mother := (elapsed<3.4 or (elapsed>=6.6 and elapsed<10.)) if before else elapsed>=3.4
			mom.head.rotation.y = -.49
			leo.head.rotation.y = .38
			expression(mom,.47,mother)
			expression(leo,.18 if scene_id=="bottled" else -1.,not mother)
			if before and elapsed>=3.4 and elapsed<6.6:
				leo.brows[0].rotation.z = -.41
				leo.brows[1].rotation.z = .41
			if before and elapsed<3.4:
				var reach := sin(PI*smoothstep(.45,3.25,elapsed))
				mom.arms[1].rotation.x = 1.33*reach
				mom.arms[1].rotation.z = .95*reach
			if before and elapsed>3.4 and elapsed<6.6:
				leo.arms[0].rotation.x = 1.1+.31*sin(elapsed*6)
			if before and elapsed>10.: leo.head.rotation.x = -.32*smoothstep(10.,13.,elapsed)
		"lesson","temper":
			mom.arms[1].rotation.x = 1.4+.56*sin(elapsed*7)
			expression(mom,-.82 if scene_id=="temper" and u<.55 else .8,true)
		"prank","decoy":
			for h in [neighbors[0],neighbors[1]]:
				h.arms[0].rotation.x = 1.55+.68*sin(elapsed*9)
				expression(h,-1.,true)
		"brace":
			leo.chest.rotation.z = -.4*sin(minf(1,u/.58)*PI)
			for arm in leo.arms: arm.rotation.x = 1.3 if u<.58 else 0.
		"assist","awake","saved":
			milo.head.rotation.x = -.55*(1.-f)
			expression(milo,1.,u>.36)
		"quiet": expression(leo,0.)
		"inherit": expression(leo,.12)
	if close and not scene_sound:
		scene_sound = true
		return true
	return false
