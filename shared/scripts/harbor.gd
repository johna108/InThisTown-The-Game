extends Node3D

const CREAM := "f5dfbb"
const INK := "202232"
const GOLD := "ffb854"
var env := Environment.new()
var sun := DirectionalLight3D.new()
var sky_mat := ShaderMaterial.new()
var lookout: MeshInstance3D
var windows: Array[MeshInstance3D] = []
var batches := {}
var frame := Transform3D.IDENTITY
var rng := RandomNumberGenerator.new()
var beacon := Node3D.new()
var pavement:ShaderMaterial
var lamps: Array[OmniLight3D] = []

# Store static pieces in local facade coordinates and batch by shape and finish.
func part(pos:Vector3,size:Vector3,col:String,kind:=0,angles:=Vector3.ZERO,lit:=false) -> void:
	var key := kind + (10 if lit else 0)
	if not batches.has(key): batches[key] = []
	batches[key].append([frame * Transform3D(Basis.from_euler(angles).scaled_local(size),pos),Color(col)])

func b(x:float,y:float,z:float,w:float,h:float,d:float,c:String,tilt:=0.0,lit:=false) -> void:
	part(Vector3(x,y,z),Vector3(w,h,d),c,0,Vector3(0,0,tilt),lit)

func ball(p:Vector3,size:Vector3,c:String,lit:=false) -> void:
	part(p,size,c,1,Vector3.ZERO,lit)

func rod(a:Vector3,end:Vector3,r:float,c:String,lit:=false) -> void:
	var dir := end-a
	part((a+end)*.5,Vector3(r,dir.length(),r),c,2,Basis(Quaternion(Vector3.UP,dir.normalized())).get_euler(),lit)

func build_batches() -> void:
	for key:int in batches:
		var shape:PrimitiveMesh
		match key%10:
			0: shape = BoxMesh.new()
			1:
				shape = SphereMesh.new()
				shape.radial_segments = 10
				shape.rings = 5
			2:
				shape = CylinderMesh.new()
				shape.radial_segments = 12
				shape.height = 1
			3:
				shape = CylinderMesh.new()
				shape.height = 1
				shape.top_radius = .38
		var mat := StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo = true
		mat.vertex_color_is_srgb = true
		mat.roughness = .72
		if key>=10:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.albedo_color = Color(1.44,1.44,1.44)
		shape.material = mat
		if key==0:
			var siding := ShaderMaterial.new()
			siding.shader = preload("res://shared/shaders/siding.gdshader")
			shape.material = siding
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = shape
		mm.instance_count = batches[key].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i,batches[key][i][0])
			mm.set_instance_color(i,batches[key][i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		add_child(node)
	batches.clear()

func wall(pos:Vector3,size:Vector3) -> void:
	var body := StaticBody3D.new()
	add_child(body)
	body.transform = frame * Transform3D(Basis.IDENTITY,pos)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(collider)

func light(p:Vector3,energy:float,radius:float) -> void:
	var l := OmniLight3D.new()
	add_child(l)
	l.position = frame*p
	l.light_color = Color("ffaf60")
	l.light_energy = energy*.48
	l.set_meta("night",energy*.48)
	l.omni_range = radius
	l.omni_attenuation = 1.18
	lamps.append(l)

func sign_at(p:Vector3,title:String,scale_px:=.005,angle:=0.0) -> void:
	var l := Label3D.new()
	add_child(l)
	l.transform = frame*Transform3D(Basis(Vector3.UP,angle),p)
	l.text = title
	l.font_size = 96
	l.pixel_size = scale_px
	l.outline_size = 5
	l.outline_modulate = Color("391f21")
	l.modulate = Color("ffebbd")

func sill(x:float,y:float) -> void:
	var pane := preload("res://shared/scripts/blocks.gd").box(self,Vector3.ZERO,Vector3(1.36,1.65,.025),"ef9855")
	pane.transform = frame*Transform3D(Basis.IDENTITY,Vector3(x,y,.25))
	var mat:StandardMaterial3D = pane.mesh.material
	mat.emission_enabled = true
	mat.emission = Color("ff9b48")
	mat.emission_energy_multiplier = 1.45
	windows.append(pane)

func flowers(p:Vector3) -> void:
	for j in 15:
		var q := p+Vector3(rng.randf_range(-.54,.54),rng.randf_range(.14,.48),rng.randf_range(-.32,.32))
		ball(q,Vector3(.57,.53,.56),["284735","466339","587a47"][j%3])
		if j%2==0:
			for k in 5:
				ball(q+Vector3(rng.randf_range(-.1,.1),.24+rng.randf()*.11,rng.randf_range(-.11,.11)),Vector3.ONE*.145,["c87299","d98ca8","857ec5","c1a8ec"][j%4+k%2])

var residents:Array[Node3D] = []
var entrances:Array[Dictionary] = []
var homes := {}

func building(asset:String,p:=Vector3.ZERO) -> Node3D:
	if not homes.has(asset): homes[asset] = load("res://shared/assets/architecture/"+asset+".glb")
	var node:Node3D = homes[asset].instantiate()
	add_child(node)
	node.transform = frame*Transform3D(Basis.IDENTITY,p)
	return node

func furnished_room(shop:bool,door:Node3D,dx:float) -> void:
	building("Grocer" if shop else "Parlor")
	var hinge := Node3D.new()
	var jamb := Node3D.new()
	add_child(jamb)
	jamb.transform = frame
	jamb.add_child(hinge)
	hinge.position = Vector3(dx-.945,0,.018)
	door.reparent(hinge)
	var body := StaticBody3D.new()
	hinge.add_child(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.885,2.7,.17)
	var collider := CollisionShape3D.new()
	collider.position = Vector3(.945,1.35,0)
	collider.shape = shape
	body.add_child(collider)
	entrances.append({"hinge":hinge,"base":frame,"offset":dx,"shop":shop,"open":false})
	wall(Vector3(0,1.5,-7.81),Vector3(9,3,.26))
	wall(Vector3(0,3.07,-4),Vector3(9,.24,8))
	wall(Vector3(dx,2.88,0),Vector3(2,.36,.39))
	for s in [-1,1]:
		wall(Vector3(s*4.37,1.5,-4),Vector3(.29,3,8))
		var width:float = 3.61-s*dx
		wall(Vector3(s*(4.5-width*.5),1.5,-.04),Vector3(width,3,.42))
		for depth in [2.35,5.56]:
			light(Vector3(s*2,2.24,-depth),4.2,4.45)
			lamps.back().light_energy = 2.05
			lamps.pop_back()
	if shop:
		wall(Vector3(-1.27,1,-3.8),Vector3(3.89,2,.74))
		wall(Vector3(-1.18,1,-7.25),Vector3(5.7,2,.74))
		wall(Vector3(3.58,.6,-5.22),Vector3(1.35,1.2,3.99))
	else:
		wall(Vector3(0,1.44,-7.43),Vector3(8.53,2.89,.87))
		wall(Vector3(-2.88,.55,-4.45),Vector3(1.51,1.1,3.68))
		wall(Vector3(2.91,.55,-4.56),Vector3(1.95,1.1,3.26))
		wall(Vector3(2.91,1.44,-4.56),Vector3(1.48,1.13,1.74))
		var screen := MeshInstance3D.new()
		screen.mesh = QuadMesh.new()
		screen.mesh.size = Vector2(1.174,.723)
		var broadcast := ShaderMaterial.new()
		broadcast.shader = Shader.new()
		broadcast.shader.code = """shader_type spatial;
render_mode unshaded;
void fragment(){
 float bar=fract(UV.y-TIME*.24);
 vec3 c=vec3(.04,.19,.3)+vec3(.04,.13,.14)*bar;
 ALBEDO=c*(.85+.15*sin(UV.y*210.0));
}"""
		screen.material_override = broadcast
		add_child(screen)
		screen.transform = frame*Transform3D(Basis(Vector3.UP,-PI/2),Vector3(2.066,1.55,-4.435))
		sign_at(Vector3(2.05,1.55,-4.435),"CURFEW\n9 PM",.0024,-PI/2)
		light(Vector3(1.84,1.44,-4.56),1.6,3.4)
		lamps.back().light_color = Color("74c9fa")
		lamps.pop_back()

func update_doors(p:Vector3,dt:float) -> void:
	for entry in entrances:
		var local:Vector3 = entry.base.affine_inverse()*p
		var dist := Vector2(local.x-entry.offset,local.z).length()
		for actor in residents:
			var delta:Vector3 = entry.base.affine_inverse()*actor.position
			dist = minf(dist,Vector2(delta.x-entry.offset,delta.z).length())
		var was_open:bool = entry.open
		entry.open = dist < (3.45 if was_open else 2.63)
		var hinge:Node3D = entry.hinge
		hinge.rotation.y = move_toward(hinge.rotation.y,1.57 if entry.open else 0.,dt*5.5)
		if entry.open!=was_open and dt>0: get_node("HarborAudio").click()

func facade(x:float,z:float,yaw:float,c:String,shop:=false,home:=false) -> void:
	frame = Transform3D(Basis(Vector3.UP,yaw),Vector3(x,0,z))
	var asset := "Mariner"
	if shop: asset = "Mercantile"
	elif c=="bc7453" or z==36: asset = "Saltbox"
	elif c=="658687" and (x>0)==(z== -16): asset = "Juniper"
	building(asset)
	var dx := 2.42 if shop else 0.
	var door := building("SeaGlass" if home else "Basil" if asset=="Juniper" else "Cardinal",Vector3(dx-.945,0,.018))
	if z==20: furnished_room(shop,door,dx)
	else: wall(Vector3(0,3,-4),Vector3(9,6,8))
	for s in [-1,1]:
		sill(s*2.48,4.62)
		if z==20 and x>0 and s==1:
			lookout = windows.back()
			ball(Vector3(2.48,4.79,.262),Vector3(.31,.415,.031),INK)
			ball(Vector3(2.48,4.14,.262),Vector3(.64,.92,.034),INK)
	if shop:
		prop("StripedCanvas",Vector3.ZERO)
		sign_at(Vector3(0,4.04,2.135),"☾  NIGHT MART",.008)
		for i in [-2,0,2]: light(Vector3(i,2.45,1.67),2.4,5)
		bike()
	else:
		for s in [-1,1]:
			sill(s*2.58,1.66)
			if home and s==1: kitchen = windows.back()
			prop("Lantern",Vector3(s*1.22,2,.22))
			flowers(Vector3(s*3.45,0,1.88))
			wall(Vector3(s*2.78,.5,1.44),Vector3(2.73,1,.175))
			for sx in [1.48,4.03]:
				wall(Vector3(s*sx,1.45,1.44),Vector3(.2,2.9,.21))
		light(Vector3(0,2.32,1.34),4,6)
		if home or (z==0 and x>0):
			b(0,2.82,2.09,3.1,.4,.08,INK)
			sign_at(Vector3(0,2.82,2.15),"12   /   HOME" if home else "COME INSIDE",.0036)
	frame = Transform3D.IDENTITY

func bike() -> void:
	var origin := Vector3(-1.35,.4,1.62)
	for s in [-1,1]:
		var hub := origin+Vector3(s*.64,0,0)
		for i in 24:
			var a := Vector3(cos(i*PI/12),sin(i*PI/12),0)*.38
			var u := Vector3(cos((i+1)*PI/12),sin((i+1)*PI/12),0)*.38
			rod(hub+a,hub+u,.065,INK)
			rod(hub,hub+a,.009,CREAM)
		rod(hub,hub+Vector3(-.15*s,.64,0),.06,"ffb216")
		rod(hub,origin,.05,"ffb216")
		rod(origin,hub+Vector3(-.15*s,.55,0),.07,"ffbd26")
	b(-1.84,1.06,1.62,.32,.09,.16,INK)
	b(-.86,1.08,1.62,.07,.06,.48,INK)

var kitchen:MeshInstance3D
var scenery := {}

func prop(asset:String,p:Vector3,yaw:=0.,size:=Vector3.ONE) -> Node3D:
	if not scenery.has(asset): scenery[asset] = load("res://shared/assets/harbor_kit/"+asset+".glb")
	var item:Node3D = scenery[asset].instantiate()
	add_child(item)
	item.transform = frame*Transform3D(Basis(Vector3.UP,yaw).scaled_local(size),p)
	return item


func coast() -> void:
	for sea in [false,true]:
		var mesh := PlaneMesh.new()
		mesh.size = Vector2(420,200) if sea else Vector2(9,80)
		if sea:
			mesh.subdivide_width = 156
			mesh.subdivide_depth = 128
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://shared/shaders/pavement.gdshader")
		mat.set_shader_parameter("sea",sea)
		if not sea: pavement = mat
		mesh.material = mat
		var m := MeshInstance3D.new()
		add_child(m)
		m.mesh = mesh
		m.position = Vector3(0,-.27,-139) if sea else Vector3.ZERO
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		var bank := FogVolume.new()
		bank.size = Vector3(135,7.5,32)
		bank.position = Vector3(0,1.35,-55)
		var sea_fog := FogMaterial.new()
		sea_fog.density = .043
		sea_fog.albedo = Color("90baf6")
		sea_fog.edge_fade = 1.35
		sea_fog.height_falloff = .24
		sea_fog.emission = Color(.014,.037,.083)
		bank.material = sea_fog
		add_child(bank)
	prop("Basalt",Vector3(22,-.7,-85))
	frame = Transform3D(Basis.IDENTITY,Vector3(22,8.4,-85))
	prop("Beacon",Vector3.ZERO)
	add_child(beacon)
	beacon.position = frame*Vector3(0,17.5,0)
	var beam := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = .5
	cone.bottom_radius = 4
	cone.height = 58
	var glow := ShaderMaterial.new()
	glow.shader = Shader.new()
	glow.shader.code = """shader_type spatial;
render_mode unshaded, blend_add;
void fragment(){
 ALBEDO=vec3(1.,.83,.58);
 ALPHA=.43*pow(max(0.,1.-UV.y*2.),1.6)*smoothstep(.0,.4,abs(dot(NORMAL,VIEW)));
}"""
	cone.material = glow
	beam.mesh = cone
	beacon.add_child(beam)
	beam.position = Vector3(-.891,-.454,0)*29.
	beam.rotation.z = -1.0996
	frame = Transform3D.IDENTITY

func lamp(x:float,z:float) -> void:
	var s := signf(x)
	var p := Vector3(x,0,z)
	rod(p,p+Vector3.UP*7.5,.23,"704531")
	b(x,6.92,z,2.5,.14,.19,"573326")
	for i in [-1,1]:
		for j in 12:
			var t := j/12.0
			var t2 := (j+1)/12.0
			rod(p+Vector3(i,7.2-sin(t*PI)*.78,-t*14),p+Vector3(i,7.2-sin(t2*PI)*.78,-t2*14),.034,INK)
	var q := p+Vector3(-s*1.45,4.55,0)
	prop("Gooseneck",p,0.0 if s<0 else PI)
	light(q-Vector3.UP*.31,13,10)
	wall(p+Vector3.UP*3,Vector3(.24,6,.24))

func roadside() -> void:
	wall(Vector3(0,-.3,0),Vector3(39,.6,80))
	for s in [-1,1]:
		b(s*12,-.18,0,15,.34,80,"465840")
		wall(Vector3(s*19,2,0),Vector3(.3,4,80))
		wall(Vector3(0,2,39.8*s),Vector3(38,4,.25))
		for j in 64:
			var z := j*1.25-39.375
			b(s*5.53,.012,z,2.05,.08,1.246,"9c9691")
			b(s*4.55,.035,z,.19,.12,1.24,"c7bdb1")
		for z in [29,12,-4,-18,-32]: lamp(s*(6.42 if z==29 else 5.45),z)
		for z in [10,28,-23]:
			prop("Pickets",Vector3(s*6.84,0,z+2.2),s*PI/2,Vector3(1.43,1,1))
			wall(Vector3(s*6.84,.53,z+2.2),Vector3(.14,1,4.66))
		for j in 560:
			var p := Vector3(s*rng.randf_range(6.7,7.88),.055,rng.randf_range(-36,32))
			part(p,Vector3(.029,rng.randf_range(.08,.19),.023),["59662d","3c6331","809451"][j%3],0,Vector3(.24,0,rng.randf_range(-.79,.79)))
		for j in 160:
			part(Vector3(s*rng.randf_range(3.15,4.5),.012,rng.randf_range(-38,38)),Vector3(.07,.01,.16),["a65426","d48b31","754e2e"][j%3],1,Vector3(0,rng.randf()*PI,0))
		for z in [0,-16,-27]:
			facade(s*10.98,z,-s*PI/2,"bc7453" if z==0 else "658687")
	facade(-9.8,20,1.02,"76a991",true)
	facade(9.8,20,-1.02,"416984")
	facade(-9.65,-36,0,"517a96",false,true)
	facade(0,36,PI,"91645a")
	for s in [-1,1]:
		prop("Pickets",Vector3(s*6.82,0,25.88),s*PI/2)
		wall(Vector3(s*6.82,.51,25.88),Vector3(.14,1,3.22))
		flowers(Vector3(s*7.55,0,24.3))
	prop("Postbox",Vector3(6.1,0,24),-.51)
	sign_at(Vector3(5.92,1.31,24.32),"08",.0019,-.51)

func detour() -> void:
	wall(Vector3(6,1.65,-6),Vector3(26,3.3,.6))
	wall(Vector3(-14.5,1.65,-6),Vector3(9,3.3,.6))
	for i in range(-19,19):
		if i>=-10 and i< -7: continue
		if i in [-4,-3,0,1,5,6] or abs(i)>7:
			for rail in [.62,1.27]: b(i+.5,rail,-6,1,.14,.12,"594034")
			continue
		for y in [.54,1.26]:
			b(i+.5,y,-6,1,.37,.13,"f5dabc")
			for j in 2: b(i+.26+j*.5,y,-5.91,.23,.43,.024,"ed521b",-.54)
		if i%2==0:
			b(i+.25,.8,-6.1,.13,1.6,.17,INK)
			b(i+.25,.09,-6,.43,.18,.86,INK)
			ball(Vector3(i+.25,1.62,-6),Vector3.ONE*.23,"ff8420",true)
	for i in range(-19,19):
		if i>=-10 and i< -7: continue
		b(i+.5,2.15,-6,1,.031,.04,INK)
		if i%2==0: b(i+.25,1.08,-6.1,.067,2.16,.071,INK)
	for x in [-5.6,-1.8,2.3,4.65]:
		light(Vector3(x,1.64,-5.45),4,3.4)
		b(x,.82,-5.83,.09,1.65,.1,INK)
		ball(Vector3(x,1.69,-5.83),Vector3(.34,.34,.18),"ffb12a",true)
		ball(Vector3(x,1.69,-5.72),Vector3(.21,.21,.09),"fff9cd",true)
		b(x+.4,.05,-5.24,.48,.1,.48,INK)
		for k in 6:
			part(Vector3(x+.4,.155+k*.107,-5.24),Vector3(.35-k*.047,.112,.35-k*.047),CREAM if k in [2,4] else "fc5717",3)
	b(0,2.05,-5.79,4.75,.67,.14,"203a4c")
	sign_at(Vector3(0,2.05,-5.7),"←   DETOUR    /    SHELTER   →",.0035)
	b(-8.5,.42,-6,3,.84,.5,"a45235")
	wall(Vector3(-8.5,.42,-6),Vector3(3,.84,.5))
	b(-8.5,.86,-6,3,.08,.54,"ffd887",0,true)
	sign_at(Vector3(-8.5,.5,-5.73),"SPACE  /  JUMP",.0035)
	b(-6,.84,-16,.9,1.68,.6,"243454")
	wall(Vector3(-6,.84,-16),Vector3(.9,1.68,.6))
	b(-6,1.2,-15.66,.65,.22,.08,"62ffff",0,true)
	sign_at(Vector3(-6,2.16,-16),"RELAY  09")

func lighting(t:float) -> void:
	if pavement: pavement.set_shader_parameter("dusk",t)
	sky_mat.set_shader_parameter("dusk",t)
	for lamp_node in lamps:
		lamp_node.light_energy = float(lamp_node.get_meta("night")) * lerpf(.11,1.,t)
	sun.light_energy = lerpf(1.02,.2,t)
	sun.light_color = Color("ffe0af").lerp(Color("95baff"),t)
	env.ambient_light_energy = lerpf(.45,.139,t)
	env.fog_light_color = Color("ffc198").lerp(Color("5878a9"),t)
	env.fog_light_energy = lerpf(.31,.123,t)

func _process(dt:float) -> void:
	beacon.rotate_y(.43*dt)

func _ready() -> void:
	rng.seed = 926
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky_mat.shader = preload("res://shared/shaders/coast_sky.gdshader")
	env.sky.sky_material = sky_mat
	env.sky.radiance_size = Sky.RADIANCE_SIZE_64
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("9cb3dc")
	env.ambient_light_sky_contribution = .15
	var forward_plus := RenderingServer.get_current_rendering_method()=="forward_plus"
	env.volumetric_fog_enabled = forward_plus
	env.volumetric_fog_density = .0035
	env.volumetric_fog_length = 108
	env.volumetric_fog_albedo = Color("819bca")
	env.fog_enabled = true
	env.fog_density = .0057
	env.fog_sky_affect = .03
	env.ssao_enabled = forward_plus
	env.ssr_enabled = forward_plus
	env.glow_enabled = true
	env.glow_intensity = .46
	env.tonemap_exposure = .82
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	add_child(sun)
	sun.rotation_degrees = Vector3(-32,36,0)
	sun.shadow_enabled = true
	lighting(1)
	coast()

	roadside()
	detour()
	build_batches()

