extends Node3D
# All parts live under Model. The controller supplies velocity and floor contact only.
const RED := "ce4123"
const HEM := "95291c"
const GOLD := "ffc344"
const IVORY := "fff0ce"
const HAIR := "45231a"
const TEAL := "175261"
const NAVY := "202e48"
const SKIN := "ce7945"
const DARK := "26171a"
var chest:Node3D
var head:Node3D
var pack:Node3D
var legs:Array[Node3D] = []
var feet:Array[Node3D] = []
var arms:Array[Node3D] = []
var eyes:Array[Node3D] = []
var brows:Array[Node3D] = []
var materials := {}
var shapes := {}
var phase := 0.0
var elapsed := 0.0
var speed := 0.0
var air := 0.0
var impact := 0.0
var jump := 0.0
var previous_y := 0.0
var grounded := true

func joint(parent:Node3D,id:String,p:Vector3) -> Node3D:
	var node := Node3D.new()
	node.name = id
	parent.add_child(node)
	node.position = p
	return node

func paint(c:String) -> Material:
	if not materials.has(c):
		if c in [RED,HEM,NAVY,TEAL,"367685","273955","dd521f","efaa1d"]:
			var cloth := ShaderMaterial.new()
			cloth.shader = preload("res://shared/shaders/canvas_weave.gdshader")
			cloth.set_shader_parameter("dye",Color(c))
			materials[c] = cloth
		else:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(c)
			mat.roughness = .49 if c in [HAIR,"603323","351a16"] else .64
			if c=="ffd974":
				mat.emission_enabled = true
				mat.emission = Color(c)
				mat.emission_energy_multiplier = 2
			materials[c] = mat
	return materials[c]

func piece(parent:Node3D,p:Vector3,mesh:Mesh,c:String) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = paint(c)
	parent.add_child(m)
	m.position = p
	return m

# Project a subdivided cube onto a filleted box, preserving flat centers.
func box(parent:Node3D,p:Vector3,size:Vector3,r:float,c:String) -> MeshInstance3D:
	var key := Vector4(size.x,size.y,size.z,r)
	if not shapes.has(key):
		var src := BoxMesh.new()
		src.subdivide_width = 7
		src.subdivide_height = 7
		src.subdivide_depth = 7
		var arr := src.get_mesh_arrays()
		var v:PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var n:PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var edge := size*.5-Vector3.ONE*r
		for i in v.size():
			var u := v[i]*2
			var center := (u*4).clamp(Vector3.ONE*-1,Vector3.ONE)*edge
			n[i] = (u-(u*4).clamp(-Vector3.ONE,Vector3.ONE)*.25).normalized()
			v[i] = center+n[i]*r
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
		shapes[key] = mesh
	return piece(parent,p,shapes[key],c)

func oval(parent:Node3D,p:Vector3,size:Vector3,c:String) -> MeshInstance3D:
	if not shapes.has("oval"):
		var sphere := SphereMesh.new()
		sphere.radial_segments = 16
		sphere.rings = 9
		shapes["oval"] = sphere
	var node := piece(parent,p,shapes["oval"],c)
	node.scale = size
	return node

func band(parent:Node3D,a:Vector3,b:Vector3,w:float,c:String) -> void:
	var m := box(parent,(a+b)/2,Vector3(w,a.distance_to(b)+w,w),w*.45,c)
	m.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

# Tapered, curved locks with an elliptical cross section.
func lock(a:Vector3,b:Vector3,c:Vector3,d:Vector3,r:float,tint:String) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 17:
		var t := i/16.0
		var p := a.bezier_interpolate(b,c,d,t)
		var tangent := a.bezier_derivative(b,c,d,t).normalized()
		var axis := tangent.cross(Vector3.BACK).normalized()
		var other := axis.cross(tangent).normalized()
		var radius := r*(.035+pow(sin((.21+.79*t)*PI),.66))
		for j in 16:
			var angle := j*TAU/16
			var radial := axis*cos(angle)+other*sin(angle)
			surface.set_normal(radial)
			surface.add_vertex(p+radial*radius)
			if i>0:
				var k := i*16+j
				var h := i*16+(j+1)%16
				for idx in [k-16,h-16,k,k,h-16,h]: surface.add_index(idx)
	piece(head,Vector3.ZERO,surface.commit(),tint)

func build_head() -> void:
	head = joint(chest,"Head",Vector3(0,.85,-.012))
	box(head,Vector3.ZERO,Vector3(.64,.57,.56),.127,SKIN)
	box(head,Vector3(0,.202,.027),Vector3(.711,.281,.645),.134,HAIR)
	box(head,Vector3(0,.1,.216),Vector3(.676,.388,.211),.098,"351a16")
	for s in [-1,1]:
		oval(head,Vector3(.309*s,-.035,0),Vector3(.112,.147,.098),SKIN)
		box(head,Vector3(.302*s,.103,-.066),Vector3(.092,.235,.344),.045,HAIR)
		var eye := joint(head,"Eye"+str(s),Vector3(.136*s,-.038,-.282))
		eyes.append(eye)
		oval(eye,Vector3.ZERO,Vector3(.047,.096,.021),DARK)
		oval(eye,Vector3(-.007,.023,-.01),Vector3.ONE*.009,IVORY)
		brows.append(box(head,Vector3(.145*s,.058,-.287),Vector3(.108,.028,.023),.011,DARK))
		for i in 3:
			oval(head,Vector3(s*(.169+i*.027),-.111+.018*(i%2),-.279-i*-.003),Vector3(.014,.014,.009),"8f4027")
		lock(Vector3(s*.22,.25,.17),Vector3(s*.41,.25,.16),Vector3(s*.32,.01,.07),Vector3(s*.385,.025,.02),.088,HAIR)
		lock(Vector3(s*.06,.3,.19),Vector3(s*.19,.36,.31),Vector3(s*.27,.08,.35),Vector3(s*.34,.12,.18),.104,"50291c")
	for i in 5:
		lock(Vector3(.21-i*.09,.29,.15),Vector3(.19-i*.09,.23,.36),Vector3(.07-i*.09,.02,.324),Vector3(.005-i*.082,.075,.23),.093,HAIR if i%2 else "512819")
	lock(Vector3(.1,.245,-.16),Vector3(-.087,.57,-.1),Vector3(-.26,.24,-.16),Vector3(-.39,.31,-.1),.133,"603323")
	lock(Vector3(.131,.297,-.21),Vector3(-.03,.411,-.332),Vector3(-.215,.064,-.314),Vector3(-.394,.223,-.22),.103,HAIR)
	lock(Vector3(.139,.25,-.249),Vector3(.25,.315,-.317),Vector3(.21,.136,-.312),Vector3(.361,.139,-.19),.092,"562c1e")
	lock(Vector3(.158,.272,-.254),Vector3(.098,.224,-.369),Vector3(.024,.118,-.302),Vector3(-.119,.121,-.312),.06,"603323")
	for s in [-1,1]:
		band(head,Vector3(0,-.141,-.283),Vector3(.046*s,-.157,-.282),.014,DARK)

func stitch(parent:Node3D,start:Vector3,end:Vector3,count:int) -> void:
	var mm := MultiMesh.new()
	var dash := BoxMesh.new()
	dash.size = Vector3(.003,start.distance_to(end)*.55/count,.003)
	dash.material = paint("e7ad73")
	mm.mesh = dash
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = count
	var rot := Basis(Quaternion(Vector3.UP,(end-start).normalized()))
	for j in count:
		mm.set_instance_transform(j,Transform3D(rot,start.lerp(end,(j+.5)/count)))
	var row := MultiMeshInstance3D.new()
	row.multimesh = mm
	parent.add_child(row)

func build_pack() -> void:
	pack = joint(chest,"MoonBag",Vector3(0,.288,.309))
	box(pack,Vector3.ZERO,Vector3(.53,.53,.241),.075,TEAL)
	box(pack,Vector3(0,.074,.111),Vector3(.511,.292,.075),.036,"367685")
	box(pack,Vector3(0,-.144,.13),Vector3(.399,.145,.07),.034,TEAL)
	oval(pack,Vector3(0,.115,.154),Vector3(.211,.211,.03),NAVY)
	oval(pack,Vector3(0,.115,.17),Vector3(.154,.154,.015),GOLD)
	oval(pack,Vector3(.027,.136,.179),Vector3(.127,.127,.012),NAVY)
	for s in [-1,1]:
		box(pack,Vector3(.156*s,-.086,.177),Vector3(.055,.194,.025),.011,"743b24")
		box(pack,Vector3(.156*s,-.056,.194),Vector3(.087,.075,.019),.009,GOLD)
		box(pack,Vector3(.156*s,-.056,.206),Vector3(.057,.049,.009),.004,"6a3923")
		box(chest,Vector3(.269*s,.416,-.22),Vector3(.069,.32,.056),.026,TEAL).rotation.z = s*.22
	stitch(pack,Vector3(-.209,-.039,.15),Vector3(.209,-.039,.15),24)
	stitch(pack,Vector3(-.207,.192,.15),Vector3(.207,.192,.15),24)
	for s in [-1,1]:
		stitch(pack,Vector3(.227*s,-.028,.15),Vector3(.227*s,.176,.15),12)
	var torch := joint(pack,"Torch",Vector3(.294,-.047,.06))
	torch.rotation.z = .2
	box(torch,Vector3.ZERO,Vector3(.068,.219,.071),.033,NAVY)
	box(torch,Vector3(0,-.087,0),Vector3(.091,.085,.095),.038,"372723")
	oval(torch,Vector3(0,-.122,.009),Vector3(.071,.026,.074),"ffd974")

func build_limb(s:int) -> void:
	var arm := joint(chest,"Shoulder"+str(s),Vector3(.414*s,.485,0))
	arms.append(arm)
	box(arm,Vector3(0,-.149,0),Vector3(.274,.5,.357),.074,RED)
	box(arm,Vector3(0,-.392,0),Vector3(.28,.091,.357),.031,HEM)
	box(arm,Vector3(0,-.49,-.014),Vector3(.239,.216,.292),.059,SKIN)
	stitch(arm,Vector3(-.109,-.377,-.179),Vector3(.109,-.377,-.179),14)
	stitch(arm,Vector3(-.109,-.377,.179),Vector3(.109,-.377,.179),14)
	var leg := joint(self,"Hip"+str(s),Vector3(.159*s,.618,0))
	legs.append(leg)
	box(leg,Vector3(0,-.215,0),Vector3(.294,.48,.352),.048,NAVY)
	box(leg,Vector3(0,-.402,0),Vector3(.298,.098,.36),.024,"273955")
	var foot := joint(leg,"Shoe",Vector3(0,-.448,0))
	feet.append(foot)
	box(foot,Vector3(0,-.055,-.046),Vector3(.29,.18,.449),.068,"efaa1d")
	box(foot,Vector3(0,-.13,-.051),Vector3(.299,.081,.47),.037,IVORY)
	for i in 3:
		box(foot,Vector3(0,.042-i*.009,-.188-.025*i),Vector3(.171,.03,.034),.011,IVORY)
	box(foot,Vector3(0,-.04,.173),Vector3(.138,.064,.018),.008,IVORY)

func _ready() -> void:
	chest = joint(self,"Coat",Vector3(0,.618,0))
	box(chest,Vector3(0,.262,0),Vector3(.654,.637,.458),.078,RED)
	box(chest,Vector3(0,-.016,0),Vector3(.663,.087,.468),.039,HEM)
	box(chest,Vector3(0,.26,-.231),Vector3(.064,.53,.022),.011,HEM)
	box(chest,Vector3(0,.544,.103),Vector3(.735,.251,.563),.12,HEM)
	box(chest,Vector3(0,.583,.092),Vector3(.719,.219,.543),.106,RED)
	box(chest,Vector3(0,.555,-.17),Vector3(.254,.158,.179),.057,IVORY)
	for s in [-1,1]:
		box(chest,Vector3(.19*s,.507,-.214),Vector3(.298,.148,.153),.072,RED).rotation.z = s*.53
		box(chest,Vector3(.196*s,.133,-.222),Vector3(.189,.162,.05),.024,HEM)
		box(chest,Vector3(.196*s,.155,-.243),Vector3(.175,.138,.025),.012,RED)
		build_limb(s)
	for i in 3:
		var y := .409-.124*i
		box(chest,Vector3(0,y,-.254),Vector3(.229,.059,.029),.014,"753625")
		box(chest,Vector3(0,y,-.273),Vector3(.158,.018,.02),.008,IVORY)
		box(chest,Vector3(-.018,y,-.286),Vector3(.092,.034,.031),.015,"ffc582").rotation.z = .14
	stitch(chest,Vector3(-.285,-.009,-.235),Vector3(.285,-.009,-.235),34)
	for s in [-1,1]:
		stitch(chest,Vector3(s*.027,.04,-.243),Vector3(s*.027,.412,-.243),23)
	build_head()
	build_pack()

func animate(dt:float,velocity:Vector3,on_ground:bool) -> void:
	elapsed += dt
	var blend := 1.-exp(-16*dt)
	speed = lerpf(speed,Vector2(velocity.x,velocity.z).length(),blend)
	var move := smoothstep(.05,3.,speed)
	var run := smoothstep(4.7,8.4,speed)
	air = lerpf(air,0. if on_ground else 1.,blend)
	if on_ground and not grounded: impact = clampf(-previous_y*.014,0,.112)
	grounded = on_ground
	previous_y = velocity.y
	impact *= exp(-13*dt)
	phase = fmod(phase+dt*move*(10.6+run*4.4)*(1.-air),TAU)
	var wave := sin(phase)
	var stride := move*(1.-air)
	var breath := sin(elapsed*2.85)*(1.-move)
	var lift := cos(phase)*cos(phase)*stride*(.054+.035*run)
	var bob := .012*breath+lift-impact*.53
	jump = lerpf(jump,clampf(velocity.y/8.,-1,1),blend)
	chest.position.y = lerpf(chest.position.y,.618+bob,1.-exp(-39.*dt))
	chest.rotation = Vector3(-stride*(.065+.134*run)-impact*1.42-.09*air,.142*wave*stride,.039*cos(phase)*stride)
	head.rotation = Vector3(-chest.rotation.x*.69+.026*breath,-chest.rotation.y*.65+.057*sin(elapsed*1.53)*(1.-move),-chest.rotation.z*.67)
	pack.position.y = .288+.019*sin(phase*2-.74)*stride+.018*air
	pack.rotation.x = .054*stride*sin(phase*2)-impact
	var blink := 1.-.94*maxf(0,1.-absf(fmod(elapsed,3.77)-3.6)*13)
	for i in 2:
		var s := i*2-1
		eyes[i].scale.y = blink
		brows[i].rotation.z = -s*(.25+.21*air+.042*breath)
		var swing := s*wave*stride
		var step := maxf(0,s*cos(phase))*stride
		var pose := lerpf(legs[i].rotation.x,swing*(.53+.22*run)+air*s*(.48+.23*jump),1.-exp(-48.*dt))
		var contact := smoothstep(-.32,.32,-s*cos(phase))*stride
		var bend := .19*step+.09*run*stride
		var shoe_pitch := pose*.44-bend
		var ground_height := .448*cos(pose)+.13*cos(shoe_pitch)+.04+maxf(.143*sin(shoe_pitch),-.245*sin(shoe_pitch))
		var flight := .618+step*(.067+.08*run)+air*(.063+s*.033)
		legs[i].position.y = lerpf(flight,ground_height,contact)
		legs[i].rotation.x = pose
		feet[i].rotation.x = shoe_pitch-pose
		arms[i].rotation = Vector3(-swing*(.68+.4*run)+.11*run+air*(.19-.46*s),0,s*(.103+.077*stride+.55*air-.16*jump*air+.018*breath))

