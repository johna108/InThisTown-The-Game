extends Node3D
const Hero = preload("res://shared/scripts/hero.gd")
const COLORS := ["ff542d","aa76ff","76cdff","ffcb51","edffff"]
var leo := Hero.new()
var milo := Hero.new()
var driver := Hero.new()
var mom := Hero.new()
var neighbors:Array[Hero] = []
var jars:Array[Node3D] = []
var labels:Array[Label3D] = []
var glass := StandardMaterial3D.new()
var kitchen := Node3D.new()
var market := Node3D.new()
var street := Node3D.new()
var truck := Node3D.new()
var cargo := Node3D.new()
var pier := Node3D.new()
var crates := Node3D.new()
var lid:Node3D
var bottle:Node3D
var marble:Node3D
var loose_jar:Node3D
var lamp := OmniLight3D.new()
var camera := Camera3D.new()
var wave := MeshInstance3D.new()
var beam := SpotLight3D.new()
var rain := CPUParticles3D.new()
var mirror:Hero
var night := false
var windows:Array[MeshInstance3D] = []
var streaks:Array[MeshInstance3D] = []
var frost := Node3D.new()
var cap_hat:Node3D
var aim := Vector3.ZERO
var distance := 6.
var tilt := .15

func box(root:Node3D,p:Vector3,size:Vector3,c:String) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return leo.piece(root,p,b,c)

func sign_at(root:Node3D,p:Vector3,title:String,h:float) -> Label3D:
	var l := Label3D.new()
	root.add_child(l)
	l.position = p
	l.text = title
	l.font_size = 64
	l.pixel_size = h/64.
	l.outline_size = 9
	l.modulate = Color("fff1c2")
	return l

func actor(h:Hero,p:Vector3,dye:String,s:float) -> void:
	if h!=leo:
		h.materials[h.RED] = leo.paint(dye)
		h.materials[h.HEM] = leo.paint(dye)
	add_child(h)
	h.position = p
	h.rotation.y = PI
	h.scale = Vector3.ONE*s
	h.pack.visible = h==leo

func jar(root:Node3D,p:Vector3,index:int,s:=1.) -> Node3D:
	var j := Node3D.new()
	root.add_child(j)
	j.position = p
	j.scale = Vector3.ONE*s
	var mesh := CylinderMesh.new()
	mesh.top_radius = .18
	mesh.bottom_radius = .2
	mesh.height = .47
	var body := leo.piece(j,Vector3.ZERO,mesh,"ffffff")
	body.material_override = glass
	var cap := CylinderMesh.new()
	cap.top_radius = .194
	cap.bottom_radius = .194
	cap.height = .082
	leo.piece(j,Vector3.UP*.26,cap,"e7a33b")
	box(j,Vector3(0,.26,.19),Vector3(.042,.065,.02),"fff1a7")
	var mist := Node3D.new()
	j.add_child(mist)
	for i in 6:
		var ball := leo.oval(mist,Vector3(.055*sin(i*1.9),-.14+i*.054,.055*cos(i*1.9)),Vector3(.235,.135,.21),COLORS[index])
		var mat := StandardMaterial3D.new()
		mat.emission_enabled = true
		mat.emission = Color(COLORS[index])
		mat.albedo_color = mat.emission
		mat.emission_energy_multiplier = 1.25
		ball.material_override = mat
	jars.append(j)
	return j

func build() -> void:
	position.x = 650
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for n in [kitchen,market,street,truck,cargo,pier,camera,lamp,wave,rain]: add_child(n)
	camera.make_current()
	camera.fov = 39
	lamp.omni_range = 12
	lamp.light_energy = 6
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.65,.91,1,.32)
	glass.roughness = .14
	actor(leo,Vector3.ZERO,"ce4123",1.)
	actor(milo,Vector3(19,0,-.45),"218d91",.94)
	actor(mom,Vector3(1.7,0,-1),"c85c86",1.15)
	actor(driver,Vector3(31,0,-1),"eeeae0",1.65)
	driver.add_child(frost)
	for i in 7:
		leo.oval(frost,Vector3(.11*i,.06*sin(i*2.),0),Vector3.ONE*(.08+i*.023),"cdfaff")
	frost.position = Vector3(.24,1.19,-.4)
	cap_hat = leo.box(leo.head,Vector3(0,.33,0),Vector3(.97,.44,.94),.12,"fffaf1")
	leo.box(cap_hat,Vector3(0,-.15,-.34),Vector3(.92,.055,.72),.018,"1a3145")
	leo.oval(milo.head,Vector3(0,.32,0),Vector3(.95,.57,.94),"f3a132")
	leo.box(driver.head,Vector3(0,.32,0),Vector3(.89,.39,.91),.09,"fffaf1")
	leo.box(driver.head,Vector3(0,.17,-.32),Vector3(.87,.06,.62),.02,"1a3145")
	lid = jar(driver.chest,Vector3(0,.55,-.33),4,.72)
	bottle = jar(leo.chest,Vector3(-.43,.21,-.32),0,.78)
	marble = leo.oval(self,Vector3(19,.1,.23),Vector3.ONE*.18,"36aeff")
	for i in 3:
		var npc := Hero.new()
		actor(npc,Vector3([8,13,27][i],0,-1.6),["713d91","438459","276485"][i],1.06)
		neighbors.append(npc)
		if i==2:
			for side in [-1,1]: leo.oval(npc.head,Vector3(side*.34,0,0),Vector3(.16,.22,.2),"ffd974")
	box(street,Vector3(16,-.17,0),Vector3(55,.33,17),"595369")
	for i in range(-5,42):
		box(street,Vector3(i,-.08,0),Vector3(.985,.16,3.8),"ab9481")
		if i%2==0: box(street,Vector3(i,0,3),Vector3(.93,.02,.09),"efb65d")
	for i in 9:
		var x := float(i*5-2)
		box(street,Vector3(x,3,-4.3),Vector3(4.94,6,3),["34707a","b6664c","655478"][i%3])
		for j in [-1,1]:
			for y in [1.55,4.45]:
				var p := Vector3(x+j*1.15,y,-2.7)
				box(street,p,Vector3(1.57,1.96,.18),"edcf98")
				windows.append(box(street,p+Vector3.BACK*.11,Vector3(1.36,1.73,.1),"ffd974" if j==1 else "27374c"))
				box(street,p+Vector3.BACK*.17,Vector3(.07,1.74,.08),"eee2c1")
		box(street,Vector3(x,3.1,-2.42),Vector3(4.95,.48,.68),"1a3544")
	for i in 6:
		var x:float = [1,8,13,20,27,32][i]
		if i in [0,4,5]: continue
		sign_at(street,Vector3(x,3.1,-2.02),["HOME","FINCH","PIKE","MILO","NIGHT MART","THURSDAY"][i],.32)
		box(street,Vector3(x,.45,-1.05),Vector3(2.7,.9,.61),"704130")
		box(street,Vector3(x,.91,-1.05),Vector3(2.86,.12,.74),"eda868")
		if i in [1,2]:
			jar(street,Vector3(x,1.23,-1),0,1.)
			labels.append(sign_at(street,Vector3(x,.62,-.705),["Groceries","Baguettes"][i-1],.21))
	jar(kitchen,Vector3(.54,1.23,-.9),0)

	for i in 4: jar(street,Vector3(19.16+.56*i,1.23,-1),1)
	for i in 8: leo.oval(street,Vector3(9.54+i*.29,.48,-1.4),Vector3(.68,1.22,.81),"315e46")
	box(street,Vector3(18,1.7,-1),Vector3(.1,3.4,.1),"183544")
	leo.oval(street,Vector3(18,3.45,-1),Vector3.ONE*.52,"ffd974")
	box(truck,Vector3(0,.86,0),Vector3(6,1.1,1.8),"eee7d5")
	box(truck,Vector3(1.92,2,0),Vector3(2.1,1.48,1.8),"f7f1da")
	box(truck,Vector3(1.91,2.14,.92),Vector3(1.78,.88,.08),"174655")
	sign_at(truck,Vector3(-.95,.97,.94),"MAPLE   DAIRY",.31)
	for x in [-2,2]:
		leo.oval(truck,Vector3(x,.49,.85),Vector3(1,1,.49),"182534")
	for i in 7: jar(truck,Vector3(-2.62+.5*i,1.74,.64),i%4,1.22)
	driver.add_child(beam)
	beam.position = Vector3(0,1,-.35)
	beam.spot_range = 10
	beam.light_energy = 13
	beam.spot_angle = 22
	beam.rotation.x = -.46
	cargo.position.x = 70
	cargo.add_child(crates)
	for i in 19:
		box(cargo,Vector3(i-9,-.1,0),Vector3(.977,.2,8),"7b5142")
	box(cargo,Vector3(0,2,-3),Vector3(19,4,.2),"23415a")
	for i in 8:
		streaks.append(box(cargo,Vector3(0,2.5,-2.85),Vector3(.13,3,.08),"ffd974"))
	box(cargo,Vector3(0,2.86,-2.7),Vector3(3.3,1.65,.16),"ceb783")
	box(cargo,Vector3(0,2.86,-2.58),Vector3(3.07,1.45,.16),"142533")
	mirror = Hero.new()
	actor(mirror,Vector3(70,1.54,-2.19),"fff7e7",.95)
	leo.box(mirror.head,Vector3(0,.29,0),Vector3(.93,.41,.89),.08,"fff8df")
	for row in 2:
		for i in 5:
			var stored := jar(crates,Vector3((i-2)*.53,.46+row*.87,0),i%4,1.31)
			if row==1 and i==1: loose_jar = stored
		box(crates,Vector3(0,.16+row*.87,.18),Vector3(2.97,.34,.63),"bb763d")
	pier.position.x = 110
	for i in range(-15,16): box(pier,Vector3(i,-.14,0),Vector3(.98,.28,6),"805338")
	box(pier,Vector3(0,-.67,-5),Vector3(65,.3,24),"21526b")
	box(pier,Vector3(5,2,-2),Vector3(.32,4,.4),"324453")
	var horn := CylinderMesh.new()
	horn.top_radius = 1.23
	horn.bottom_radius = .25
	horn.height = 2.65
	leo.piece(pier,Vector3(5,4,-2),horn,"bb7040").rotation.z = -PI/2
	var tank := jar(pier,Vector3(2.5,1.45,-2),1,4.6)
	for i in 6: tank.get_child(3).get_child(i).material_override = jars[9+i%4].get_child(3).get_child(i).material_override
	sign_at(pier,Vector3(-6,3,-1),"CAB",.48)
	var hoop := TorusMesh.new()
	hoop.inner_radius = .96
	hoop.outer_radius = 1
	wave.mesh = hoop
	wave.rotation.x = PI/2
	rain.emitting = false
	rain.amount = 530
	rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(8,.2,3)
	rain.initial_velocity_min = 3
	rain.initial_velocity_max = 5
	rain.direction = Vector3.DOWN
	var drop := SphereMesh.new()
	drop.radius = .034
	drop.height = .12
	drop.material = leo.paint("ffd974")
	rain.mesh = drop

func frame(x:float,y:float,d:float,z:=0.,pitch:=.15) -> void:
	aim = Vector3(x,y,z)
	distance = d
	tilt = pitch

func render(dt:float,t:float,speed:float) -> void:
	leo.animate(dt,Vector3(speed,0,0),true)
	if absf(speed)>.01: leo.rotation.y = -signf(speed)*PI/2
	for h in [milo,driver,mom,mirror]:
		h.animate(dt,Vector3.ZERO,true)
	for j in jars:
		j.get_child(3).rotation.y += dt*3
		j.get_child(3).scale.y = .91+.09*sin(t*5+j.position.x)
	camera.position = aim+Vector3(0,tilt*distance,distance)
	camera.look_at(global_position+aim)
	lamp.position = aim+Vector3(-1,2,2.5)
	lamp.light_color = Color("9ecaff" if night else "ffe2bb")
	rain.position = aim+Vector3.UP*6

