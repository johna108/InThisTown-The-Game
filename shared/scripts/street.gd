extends Node3D
const B = preload("res://shared/scripts/blocks.gd")
var env := Environment.new()
var sun := DirectionalLight3D.new()
var windows: Array[MeshInstance3D] = []

func box(x:float,y:float,z:float,w:float,h:float,d:float,c:String,solid:=false,lit:=false) -> MeshInstance3D:
	var m := B.box(self,Vector3(x,y,z),Vector3(w,h,d),c,solid)
	if lit:
		var mat: StandardMaterial3D = m.mesh.material
		mat.emission_enabled = true
		mat.emission = Color(c)
	return m

func signpost(x:float,y:float,z:float,title:String,angle:=0.0) -> void:
	var l := Label3D.new()
	add_child(l)
	l.position = Vector3(x,y,z)
	l.rotation.y = angle
	l.text = title
	l.font_size = 80
	l.pixel_size = .006
	l.outline_size = 18
	l.outline_modulate = Color("162035")

func glow(x:float,y:float,z:float) -> void:
	var light := OmniLight3D.new()
	add_child(light)
	light.position = Vector3(x,y,z)
	light.light_color = Color("ffb76b")
	light.light_energy = 3
	light.omni_range = 8

func house(x:float,z:float,angle:float,color:String,door:String) -> void:
	var front := Node3D.new()
	add_child(front)
	front.position = Vector3(x,0,z)
	front.rotation.y = angle
	var start := get_child_count()
	box(0,2.6,-4,10,5.2,8,color,true)
	box(0,5.15,-4,10.6,.32,8.8,"232942")
	for s in [-1,1]:
		box(s*2.65,6.1,-4,5.8,.32,8.8,"363049").rotation.z = -s*.36
		box(s*2.85,1.85,.05,2.1,1.9,.17,"283148")
		for k in [-1,1]:
			windows.append(box(s*2.85+k*.47,1.85,.15,.84,1.58,.06,"ffc074",false,true))
		box(s*2.85,3.22,.05,2.45,.16,.5,"fff1cb")
		box(s*1.42,1.45,1.3,.16,2.9,.16,"f5debe",true)
	box(0,3,.7,3.3,.23,1.8,"322d42")
	box(0,1.31,.09,1.65,2.62,.18,door)
	box(.59,1.1,.22,.14,.14,.13,"ffcb68",false,true)
	box(0,2.1,.2,.95,.52,.04,"ffcc83",false,true)
	box(3.5,6,-5,1,3,1,"965654")
	glow(0,2.5,1.2)
	for i in range(start,get_child_count()):
		get_child(start).reparent(front,false)

func _ready() -> void:
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("ffaf8c")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a8b4f5")
	env.ambient_light_energy = .55
	env.fog_enabled = true
	env.fog_density = .009
	env.fog_light_color = Color("e1999a")
	add_child(sun)
	sun.rotation_degrees = Vector3(-22,54,0)
	sun.light_color = Color("ffb17b")
	sun.light_energy = .72
	sun.shadow_enabled = true
	box(0,-.22,0,42,.4,82,"426957",true)
	box(0,-.1,0,9,.2,80,"424359",true)
	for i in range(-9,10):
		box(0,.01,i*4,.12,.015,1.9,"ffbb60")
	for s in [-1,1]:
		box(5.6*s,0,0,2.2,.035,80,"ac9ca2")
		box(19*s,2,0,.4,4,81,"664854",true)
		box(0,2,40*s,38,4,.4,"664854",true)
		for i in range(-2,3):
			var z := i*14
			var x:int = 10*s
			house(x,z,-s*PI/2,["b87669","698898","e3ab78","6a9691","b88a91"][i+2],"b93740")
			box(8.3*s,0,z,3.5,.04,3,"beada0")
			box(x,2,z+6.5,.56,4,.56,"5c4040",true)
			for j in 3:
				box(x,4+j*1.45,z+6.5,4.8-j,2.4,4.8-j,"234956").rotation.y = j*.52
			box(4.8*s,2.15,z+4,.13,4.3,.13,"22263b",true)
			box(4.4*s,4.32,z+4,1.05,.15,.24,"24273d")
			box(4*s,4.16,z+4,.54,.2,.44,"ffcf82",false,true)
			glow(4*s,3.8,z+4)
	house(0,-36,0,"517a96","198de7")
	signpost(0,3.66,-35,"12   /   HOME")
	signpost(9.5,3.6,0,"COME INSIDE",-PI/2)
	box(0,2,37,14,4,5,"9c5647",true)
	signpost(0,3.4,34.4,"NIGHT MART",PI)
	for i in range(-3,4):
		box(i*1.7,1.6,34.42,1.55,2.55,.12,"ffcc85",false,true)
	box(6,1.65,-6,26,3.3,.6,"443749",true)
	for i in range(-6,18):
		box(i,1.4,-5.66,.85,.38,.08,"ff8045",false,true).rotation.z = .32
	signpost(0,2.36,-5.6,"←   DETOUR       /       SHELTER   →")
	box(-14.5,1.65,-6,9,3.3,.6,'443749',true)
	box(-8.5,.42,-6,3,.84,.5,"bc6944",true)
	box(-8.5,.86,-6,3,.08,.54,"ffd887",false,true)
	signpost(-8.5,1.65,-5.65,"SPACE   /   JUMP")
	box(-6,.84,-16,.9,1.68,.6,"243454",true)
	box(-6,1.2,-15.66,.65,.22,.08,"62ffff",false,true)
	signpost(-6,2.16,-16,"RELAY  09")
	for i in range(-4,5):
		box(i*6,4,-46,5,10+sin(i*4)*6,6,"38384e")
