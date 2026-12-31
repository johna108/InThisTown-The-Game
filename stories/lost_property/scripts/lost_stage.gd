extends Node3D
const Hero = preload("res://shared/scripts/hero.gd")
var kid := Hero.new()
var me := Hero.new()
var janitor := Hero.new()
var pupils:Array[Hero] = []
var shirts:Array[Node3D] = []
var desk := Node3D.new()
var school := Node3D.new()
var doubles:Array[Hero] = []
var drawer := Node3D.new()
var collar:Label3D
var register:Label3D

func build_classroom() -> void:
	block(self,Vector3(60,-.15,-3),Vector3(22,.3,16),"8c6556")
	block(self,Vector3(60,4,-7),Vector3(22,8,.2),"315459")
	block(self,Vector3(60,3.6,-6.8),Vector3(10,1.5,.16),"19393b")
	register = tag(self,Vector3(60,3.6,-6.68),"LOST CHILDREN   /   2006 – 2026",.43)
	for row in 3:
		for column in 5:
			var table := Node3D.new()
			var x := 60.+(column-2)*2.35
			var z := -4.9+row*1.85
			make_desk(table,x,z)
			var number := row*5+column+7
			var title := "%02d"%number
			if number==18: title = "18   /   KIT   /   TUE"
			if number==20: title = "20   /   YOU"
			tag(table,Vector3(0,.65,.39),title,.13)
			if row<2:
				var pupil := Hero.new()
				person(pupil,x,z-.58,.84,["ac513a","487985","d59739"][column%3])
				pupil.chest.rotation.x = -.68
				pupil.head.rotation.x = -.45
	add_child(drawer)
	drawer.position = Vector3(60,0,-1.2)
	block(drawer,Vector3(0,.63,.47),Vector3(1.48,.31,.12),"723923")
	block(drawer,Vector3(0,.64,.56),Vector3(.43,.07,.08),"f6bb58")
	for i in 5:
		var twin := Hero.new()
		person(twin,57.65,-1.75,.86,"3885a5")
		twin.oval(twin.head,Vector3(0,.31,.01),Vector3(.97,.54,.97),"178b91")
		twin.box(twin.head,Vector3(0,.204,-.245),Vector3(.79,.072,.56),.035,"15616b")
		twin.oval(twin.head,Vector3(0,.59,0),Vector3(.13,.09,.13),"ffc244")
		twin.oval(twin.head,Vector3(0,-.151,-.29),Vector3(.16,.032,.025),"451d23")
		twin.hide()
		doubles.append(twin)
	collar = tag(coat,Vector3(0,.22,.335),"20",.14)
	collar.modulate = Color("ffebbb")
	var lamp := OmniLight3D.new()
	add_child(lamp)
	lamp.position = Vector3(60,4,-3)
	lamp.omni_range = 10
	lamp.light_energy = 5
	lamp.light_color = Color("ffd992")
var office := Node3D.new()
var sash := Node3D.new()
var coat := Node3D.new()
var pin := Node3D.new()
var tooth := Node3D.new()
var coin := Node3D.new()
var whistle := Node3D.new()
var mark:Label3D
var spare:MeshInstance3D
var mouth:MeshInstance3D
var rain := CPUParticles3D.new()
var ring := MeshInstance3D.new()
var tracks:Array[MeshInstance3D] = []

func block(parent:Node3D,p:Vector3,size:Vector3,color:String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return kid.piece(parent,p,mesh,color)

func tag(parent:Node3D,p:Vector3,value:String,height:float) -> Label3D:
	var l := Label3D.new()
	parent.add_child(l)
	l.position = p
	l.text = value
	l.font_size = 64
	l.pixel_size = height/64.
	l.outline_size = 6
	l.modulate = Color("ffedbb")
	return l

func person(h:Hero,x:float,z:float,s:float,dye:String) -> void:
	if dye!=h.RED: h.materials[h.RED] = kid.paint(dye)
	if h!=me: h.materials[h.HEM] = kid.paint("203c50")
	add_child(h)
	h.scale = Vector3.ONE*s
	h.rotation.y = PI
	h.position = Vector3(x,0,z)
	h.pack.hide()

func make_desk(root:Node3D,x:float,z:float) -> void:
	add_child(root)
	root.position = Vector3(x,0,z)
	kid.box(root,Vector3(0,.83,0),Vector3(1.68,.14,.85),.04,"cc773b")
	block(root,Vector3(0,.64,0),Vector3(1.45,.26,.75),"854632")
	for side in [-1,1]:
		for depth in [-1,1]:
			block(root,Vector3(.64*side,.34,.29*depth),Vector3(.09,.67,.09),"235064")
			kid.oval(root,Vector3(.64*side,.08,.29*depth),Vector3(.18,.16,.17),"172634")
		block(root,Vector3(.37*side,.65,.39),Vector3(.22,.045,.04),"e5b671")

func build() -> void:
	for prop in [coat,pin,coin,sash,ring,rain]: add_child(prop)
	person(kid,1,-.1,.86,"3885a5")
	person(me,0,.32,1.,"ce4123")
	me.pack.show()
	me.rotation.y = -1.96
	kid.oval(kid.head,Vector3(0,.31,.01),Vector3(.97,.54,.97),"178b91")
	kid.box(kid.head,Vector3(0,.204,-.245),Vector3(.79,.072,.56),.035,"15616b")
	kid.oval(kid.head,Vector3(0,.59,0),Vector3(.13,.09,.13),"ffc244")
	person(janitor,29.55,-3,1.15,"406459")
	janitor.position.y = .48
	kid.box(janitor.head,Vector3(0,-.115,-.292),Vector3(.24,.065,.055),.02,"a49989")
	for i in 3:
		var child := Hero.new()
		person(child,24+i*.85,-.65,.8+.055*i,"efe3cc")
		pupils.append(child)
		child.oval(child.head,Vector3(0,.33,0),Vector3(.95,.54,.95),["c64344","844888","d67e2f"][i])
		child.oval(child.head,Vector3(0,.57,0),Vector3(.19,.19,.19),"fff1c9")
		var shirt := Node3D.new()
		add_child(shirt)
		shirts.append(shirt)
		kid.box(shirt,Vector3.ZERO,Vector3(.61,.55,.55),.07,"245c89")
		for side in [-1,1]:
			block(shirt,Vector3(side*.34,.12,0),Vector3(.18,.22,.32),"245c89")
		block(shirt,Vector3(.15,.09,.29),Vector3(.12,.15,.025),"ffd974")
	mouth = kid.oval(kid.head,Vector3(0,-.151,-.29),Vector3(.16,.095,.025),"451d23")
	spare = kid.box(kid.head,Vector3(0,-.129,-.306),Vector3(.042,.042,.015),.004,"fff3dd")
	for side in [-1,1]:
		kid.box(kid.head,Vector3(side*.043,-.129,-.306),Vector3(.037,.037,.013),.004,"fff3dd")
		kid.box(coat,Vector3(side*.355,.08,0),Vector3(.215,.48,.42),.06,"ffc025")
		tracks.append(block(self,Vector3(12+side*.16,.012,.1+side*.25),Vector3(.1,.009,.048),"e4d2af"))
	kid.box(coat,Vector3.ZERO,Vector3(.66,.64,.61),.085,"fcb51b")
	kid.oval(coat,Vector3(0,.29,-.15),Vector3(.79,.37,.58),"ffcf45")
	for i in 3: block(coat,Vector3(0,.15-.15*i,.31),Vector3(.05,.05,.02),"684336")
	kid.box(pin,Vector3.ZERO,Vector3(.21,.245,.05),.03,"ffd974")
	tag(pin,Vector3(0,0,.03),"S",.16)
	kid.oval(coin,Vector3.ZERO,Vector3(.15,.15,.035),"ffd974")
	make_desk(desk,7,-.34)
	make_desk(office,28,-3.2)
	desk.add_child(tooth)
	tooth.position = Vector3(-.53,.51,.46)
	kid.oval(tooth,Vector3(0,.03,0),Vector3(.29,.14,.16),"ef678d")
	kid.box(tooth,Vector3(0,-.065,.05),Vector3(.18,.19,.15),.045,"fffced")
	tag(desk,Vector3(.3,.81,.433),"AB   TJ   L+P   ED   MM",.088)
	mark = tag(desk,Vector3(-.56,.8,.436),"K",.13)
	office.add_child(whistle)
	whistle.position = Vector3(0,1.16,.2)
	block(office,Vector3(.32,1.1,0),Vector3(.43,.42,.46),"20546a")
	kid.oval(whistle,Vector3.ZERO,Vector3(.46,.44,.25),"f8a933")
	block(whistle,Vector3(.25,.035,0),Vector3(.36,.14,.15),"bf7923")
	tag(whistle,Vector3(0,0,.135),"K",.24)
	build_street()
	var fill := OmniLight3D.new()
	add_child(fill)
	fill.position = Vector3(28,2.9,-2.55)
	fill.light_color = Color("ffcf8e")
	fill.light_energy = 3
	fill.omni_range = 5
	var hoop := TorusMesh.new()
	hoop.inner_radius = .96
	hoop.outer_radius = 1.
	hoop.material = kid.paint("ffd974")
	ring.mesh = hoop
	ring.rotation.x = PI/2
	rain.amount = 650
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(9,.2,5)
	rain.direction = Vector3(-.2,-1,0)
	rain.spread = 4
	rain.initial_velocity_min = 7
	rain.initial_velocity_max = 10
	var drop := BoxMesh.new()
	drop.size = Vector3(.009,.125,.009)
	drop.material = kid.paint("b4ccda")
	rain.mesh = drop
	rain.emitting = false

func build_street() -> void:
	block(self,Vector3(15,-.16,0),Vector3(60,.31,24),"506174")
	for i in range(-6,43):
		block(self,Vector3(i,-.07,0),Vector3(.985,.14,3.45),"a49386")
		block(self,Vector3(i,-.04,1.86),Vector3(.94,.09,.24),"e5cda9")
		if i%2==0: block(self,Vector3(i,0,3),Vector3(1,.01,.08),"ffd273")
	for i in range(-1,7):
		var x := float(i*6)
		if i==5 or i==4: continue
		block(self,Vector3(x,3,-5),Vector3(5.98,6,4),["af6048","46767b","b87753","4d6280"][i%4])
		for j in 4:
			for y in [1.42,4.42]:
				var p := Vector3(x-2.1+j*1.4,y,-2.94)
				block(self,p,Vector3(1.18,1.95,.12),"f3d9ac")
				block(self,p+Vector3.BACK*.08,Vector3(1.,1.78,.08),"ffd974" if j==1 else "25435c")
				block(self,p+Vector3.BACK*.13,Vector3(.06,1.8,.05),"eed2a3")
		block(self,Vector3(x,3.08,-2.75),Vector3(5.9,.82,.22),"183a49")
		tag(self,Vector3(x,3.08,-2.6),["BAKERY","POST   OFFICE","NIGHT   MART","BOOKS"][i%4],.43)
		for j in 14:
			block(self,Vector3(x-2.8+j*.43,2.56,-2.53),Vector3(.43,.19,.95),"f9dfa9" if j%2 else "bb4334").rotation.x = .18
	for x in [3,9,15,21,33]:
		block(self,Vector3(x,1.5,-1.6),Vector3(.21,3,.21),"603b31")
		for h in 3:
			kid.oval(self,Vector3(x+.46*sin(h*4),3+h*.5,-1.6),Vector3(1.8,1.7,1.6),["397368","618552","9ba557"][h])
	for i in 17:
		block(self,Vector3(19+i*.26,.49,-1.26),Vector3(.12,1,.11),"24526a")
	block(self,Vector3(21,1,-1.26),Vector3(4.5,.11,.14),"d8a356")
	add_child(school)
	school.position = Vector3(28,0,-2)
	var first := get_child_count()
	for y in [.27,4.6]:
		block(self,Vector3(28,y,-2.45),Vector3(11,.55 if y<1 else 2.4,1),"a34835")
	for x in [24,32]:
		block(self,Vector3(x,2,-2.45),Vector3(3,5,1),"a34835")
		for j in 12: block(self,Vector3(x,.25*j+.5,-1.94),Vector3(3,.018,.04),"d58a62")
	block(self,Vector3(28,3.98,-1.88),Vector3(5,.75,.16),"163446")
	tag(self,Vector3(28,4,-1.76),"SCHOOL   OFFICE",.44)
	block(self,Vector3(28,2,-5),Vector3(6,4,.1),"457577")
	block(self,Vector3(28,.49,-3.4),Vector3(6,.1,3),"edbd88")
	var initial := tag(self,Vector3(30.95,2.3,-1.85),"K",1.25)
	initial.rotation.z = -.17
	office.position.y = .55
	for x in [25.6,30.4]: block(self,Vector3(x,2,-1.98),Vector3(.2,3,.27),"ffdeaa")
	block(sash,Vector3(0,1.45,0),Vector3(4.68,2.9,.09),"256078")
	for j in 11: block(sash,Vector3(0,.12+j*.26,.055),Vector3(4.7,.037,.03),"427b88")
	block(sash,Vector3.ZERO,Vector3(4.76,.16,.23),"ffc460")
	sash.position = Vector3(28,2.25,-2.18)
	for i in range(get_child_count()-1,first-1,-1):
		get_child(i).reparent(school)
	sash.reparent(school)
	janitor.reparent(school)
