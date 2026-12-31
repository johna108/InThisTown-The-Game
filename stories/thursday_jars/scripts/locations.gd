extends "res://stories/thursday_jars/scripts/stage.gd"

var tool := Node3D.new()
var book := Node3D.new()
var latch_gate := Node3D.new()
var hose := Node3D.new()
var bay_light := OmniLight3D.new()
var shop_clock := Node3D.new()

func spectacles(h:Hero, tint:String) -> void:
	for side in [-1,1]:
		var rim := TorusMesh.new()
		rim.inner_radius = .093
		rim.outer_radius = .109
		leo.piece(h.head,Vector3(side*.138,-.04,-.308),rim,tint).rotation.x = PI/2
	leo.band(h.head,Vector3(-.04,-.04,-.31),Vector3(.04,-.04,-.31),.016,tint)

func wardrobe(h:Hero,skin:String,hair:String,coat:String) -> void:
	# Keep the rig, replace Leo's toggles, pockets, hood and swept fringe.
	for mesh in h.chest.get_children():
		if mesh is MeshInstance3D: mesh.hide()
	for mesh in h.head.get_children():
		if mesh is MeshInstance3D and mesh.material_override in [h.paint(h.HAIR),h.paint("50291c"),h.paint("512819"),h.paint("603323"),h.paint("351a16"),h.paint("562c1e")]:
			mesh.hide()
	for child in h.find_children("*","MeshInstance3D",true,false):
		if child.material_override==h.paint(h.SKIN): child.material_override = leo.paint(skin)
	leo.box(h.chest,Vector3(0,.25,0),Vector3(.67,.68,.48),.09,coat)
	leo.box(h.head,Vector3(0,.229,.028),Vector3(.716,.24,.625),.096,hair)
	leo.box(h.head,Vector3(0,.044,.214),Vector3(.681,.43,.22),.09,hair)

func cast() -> void:
	wardrobe(mom,"e09c6b","542433","ba4561")
	leo.oval(mom.head,Vector3(.19,.39,.17),Vector3(.49,.46,.48),"542433")
	leo.box(mom.head,Vector3(0,.235,0),Vector3(.74,.087,.665),.035,"ffaf81")
	for side in [-1,1]:
		leo.oval(mom.head,Vector3(.342*side,-.133,-.07),Vector3.ONE*.09,"ffcf64")
		leo.band(mom.chest,Vector3(.24*side,.54,-.233),Vector3(.15*side,.32,-.25),.065,"fff1ce")
	leo.box(mom.chest,Vector3(0,.11,-.24),Vector3(.53,.54,.055),.023,"fff1ce")
	leo.box(mom.chest,Vector3(0,.08,-.276),Vector3(.34,.18,.03),.012,"ed8d78")
	wardrobe(milo,"975431","231927","18797c")
	milo.scale = Vector3(.86,.97,.9)
	for i in 6: leo.oval(milo.head,Vector3(-.28+.11*i,.145,-.255),Vector3.ONE*(.14+.04*sin(i)),"231927")
	for y in [.06,.36]: box(milo.chest,Vector3(0,y,-.247),Vector3(.61,.083,.028),"ffdf96")
	var finch := neighbors[0]
	wardrobe(finch,"95593f","ddc9c5","633976")
	finch.scale = Vector3(1.21,1.,1.07)
	finch.position.x = 8.67
	for i in 9:
		leo.oval(finch.head,Vector3(.34*cos(i*.7),.23+.09*sin(i*3.),.28*sin(i*.7)),Vector3.ONE*.31,"ddc9c5")
	spectacles(finch,"531e3b")
	for i in 7: leo.oval(finch.chest,Vector3((i-3)*.073,.37+.012*(i-3)*(i-3),-.26),Vector3.ONE*.064,"fff1d0")
	var baker := neighbors[1]
	wardrobe(baker,"e2a474","883c1f","427454")
	baker.scale = Vector3(1.24,1.13,1.12)
	baker.position.x = 13.68
	leo.box(baker.head,Vector3(0,.33,0),Vector3(.75,.28,.68),.045,"ffefcc")
	for i in 4: leo.oval(baker.head,Vector3((i-1.5)*.19,.52,0),Vector3(.36,.36,.73),"fff8df")
	for side in [-1,1]:
		leo.oval(baker.head,Vector3(side*.099,-.112,-.307),Vector3(.227,.078,.056),"752d19").rotation.z = -side*.24
	leo.box(baker.chest,Vector3(0,.148,-.246),Vector3(.52,.65,.063),.025,"fff2cf")
	var vale := neighbors[2]
	wardrobe(vale,"bd8059","565566","253858")
	vale.scale = Vector3(.92,1.19,1.)
	spectacles(vale,"14192c")
	leo.box(vale.head,Vector3(0,.282,0),Vector3(.75,.18,.69),.07,"16314d")
	leo.box(vale.head,Vector3(0,.215,-.34),Vector3(.68,.044,.26),.016,"38697a")
	box(vale.chest,Vector3(-.17,.4,-.257),Vector3(.21,.11,.028),"f6cc5e")
	for h:Hero in [driver,mirror]:
		wardrobe(h,"91aebe","213043","ece4cb")
		h.head.scale = Vector3(.87,1.06,.98)
		for side in [-1,1]:
			leo.box(h.chest,Vector3(.21*side,.53,-.24),Vector3(.23,.33,.11),.045,"172f45").rotation.z = side*.38
			for i in 3: leo.oval(h.chest,Vector3(.15*side,.09+i*.126,-.255),Vector3.ONE*.053,"c89738")
		leo.box(h.head,Vector3(0,.153,-.327),Vector3(.82,.08,.61),.025,"18283d")

func build_locations() -> void:
	cast()
	# Home. The sink and the stack of clean plates establish Leo's chore.
	box(kitchen,Vector3(1,2,-2.72),Vector3(18,7,.24),"408783")
	for i in range(-5,8):
		box(kitchen,Vector3(i,-.09,0),Vector3(.99,.17,8),"ad6742" if i%2 else "b9774e")
		for row in 3:
			box(kitchen,Vector3(i*.55,1.21+.285*row,-2.56),Vector3(.542,.278,.064),"ffedc8" if (i+row)%3 else "eed6ae")
		if i not in [0,1,2]:
			leo.box(kitchen,Vector3(i,2.66,-2.29),Vector3(.985,1.34,.57),.04,"f7c48a")
			leo.box(kitchen,Vector3(i,2.68,-1.99),Vector3(.81,1.13,.05),.018,"e9a76a")
			leo.oval(kitchen,Vector3(i+.34,2.26,-1.91),Vector3.ONE*.081,"473128")
	box(kitchen,Vector3(1,2.71,-2.54),Vector3(2.83,1.87,.08),"9dd7e5")
	for i in [-.48,1.,2.48]: box(kitchen,Vector3(i,2.71,-2.42),Vector3(.104,1.97,.17),"ffe4b6")
	for y in [1.78,2.73,3.64]: box(kitchen,Vector3(1,y,-2.42),Vector3(3.08,.11,.18),"ffe4b6")
	for px in [-1.,1.,3.]:
		box(kitchen,Vector3(px,.45,-.99),Vector3(1.98,.9,.61),"39716b")
		box(kitchen,Vector3(px,.921,-.99),Vector3(2.,.115,.76),"efb57b")
		leo.box(kitchen,Vector3(px,.68,-.67),Vector3(1.81,.33,.052),.022,"539487")
		leo.box(kitchen,Vector3(px,.69,-.611),Vector3(.46,.069,.078),.025,"efbf62")
	for i in 6: leo.oval(kitchen,Vector3(-.69,1.018+.057*i,-.97),Vector3(.89,.11,.61),"f5f3d8" if i%2 else "b7d9dd")
	leo.oval(kitchen,Vector3(1.46,1.01,-.97),Vector3(.82,.078,.54),"fff0cd")
	for i in 2: leo.box(kitchen,Vector3(1.46,1.09+.081*i,-.97),Vector3(.52,.082,.39),.037,"553020").rotation.y = .2-i*.55
	kitchen.add_child(tool)
	tool.position = Vector3(.94,.71,-.56)
	leo.box(tool,Vector3.ZERO,Vector3(.65,.09,.09),.035,"27364a")
	for side in [-1,1]: box(tool,Vector3(.32,.07*side,0),Vector3(.17,.064,.084),"c9e3e6")
	# Door frames mark the exits at the edges of the indoor walkable spaces.
	for i in 3:
		var root := kitchen if i==0 else market
		var edge:float = [3.96,24.98,29.05][i]
		var tint := "774737" if i==0 else "43616b"
		box(root,Vector3(edge,1.42,-.59),Vector3(.21,2.84,2.68),tint)
		box(root,Vector3(edge,2.88,-.59),Vector3(.38,.19,3.04),"efdfbb")
		box(root,Vector3(edge,1.4,.81),Vector3(.35,2.8,.18),"efdfbb")
		box(root,Vector3(edge,1.2,.936),Vector3(.12,.52,.11),"c39248")
	# Night Mart. Walk from the front aisle through the till to the loading door.
	box(market,Vector3(27,2,-3.14),Vector3(16,7,.22),"183744")
	for i in range(-7,8):
		for j in range(-3,5):
			box(market,Vector3(27+i*.71,-.08,j*.71),Vector3(.704,.156,.704),"e3dcbf" if (i+j)%2 else "427779")
	for px in [23.8,25.4,28.6,30.2]:
		box(market,Vector3(px,1.53,-2.87),Vector3(1.55,3.06,.26),"673625")
		for row in 4:
			var y := .49+.59*row
			box(market,Vector3(px,y,-2.53),Vector3(1.58,.095,.56),"e8b773")
			for i in 5:
				var dye:String = ["dc5041","58a99a","eab138","ab6893"][(row+i/3)%4]
				var at := Vector3(px+.283*(i-2),y+.243,-2.51)
				leo.box(market,at,Vector3(.238,.39,.27),.025,dye)
				box(market,at+Vector3(0,.02,.14),Vector3(.19,.12,.013),"ffeac5")
	box(market,Vector3(27,.46,-.98),Vector3(2.72,.92,.64),"1e595a")
	box(market,Vector3(27,.938,-.98),Vector3(2.84,.106,.77),"f6c989")
	leo.box(market,Vector3(27.92,1.21,-1),Vector3(.64,.45,.45),.055,"303643")
	box(market,Vector3(27.92,1.3,-.761),Vector3(.49,.13,.02),"98dfae")
	market.add_child(book)
	book.position = Vector3(26.38,1.16,-.84)
	book.rotation.x = -.65
	for side in [-1,1]:
		box(book,Vector3(.167*side,0,0),Vector3(.321,.42,.06),"fff1c6")
		for i in 5: box(book,Vector3(.167*side,.12-.058*i,.036),Vector3(.235,.013,.01),"695549")
	sign_at(market,Vector3(27,2.89,-2.27),"NIGHT MART",.295)
	market.add_child(shop_clock)
	shop_clock.position = Vector3(27,2.38,-2.69)
	leo.oval(shop_clock,Vector3.ZERO,Vector3(.56,.56,.11),"ffebc8")
	leo.band(shop_clock,Vector3(0,0,.07),Vector3(-.06,.14,.07),.024,"283441")
	leo.band(shop_clock,Vector3(0,0,.07),Vector3(.19,0,.07),.021,"283441")
	# Finch's garden, Pike's bakery and Milo's stoop.
	for px in [6.,10.7,15.4,21.8]:
		box(street,Vector3(px,.77,-1.87),Vector3(.22,1.55,.24),"61402d")
		for i in 5:
			leo.oval(street,Vector3(px+.54*cos(i*2),1.95+.43*sin(i*2),-1.87),Vector3(1.37,1.45,1.1),"457f49" if i%2 else "326951")
	for px in [8.,13.,20.]:
		box(street,Vector3(px,.04,-1.32),Vector3(3.76,.086,1.72),"945944")
		for side in [-1,1]: box(street,Vector3(px+side*1.46,1.69,-1.53),Vector3(.12,3.38,.13),"ffebbe")
	for i in 4:
		leo.oval(street,Vector3(12.11+i*.16,1.13,-.94),Vector3(.17,.21,.52),"ec9a41").rotation.z = .35
	street.add_child(latch_gate)
	latch_gate.position = Vector3(8.96,0,-.48)
	for i in 6: box(latch_gate,Vector3(.18*i,.51,0),Vector3(.146,1.,.094),"eee2ba")
	for y in [.3,.71]: box(latch_gate,Vector3(.46,y,-.06),Vector3(1.11,.1,.087),"9b714b")
	box(street,Vector3(28,1.46,-2.42),Vector3(5.46,2.94,.33),"233b4c")
	for i in 11: box(street,Vector3(28,.14+i*.239,-2.22),Vector3(5.33,.186,.12),"536978")
	sign_at(street,Vector3(28,3.25,-2.1),"NIGHT MART   •   DELIVERIES",.32)
	for i in 5:
		box(street,Vector3(23+i,.06,-1.6),Vector3(.95,.12,1.5),"815439")
	# A brass pump connects the intake on the loading dock to the glass rack.
	truck.add_child(hose)
	var knots := PackedVector3Array([Vector3(-4,.11,1.18),Vector3(-3.3,.14,1.18),Vector3(-3.16,.45,1.18),Vector3(-3.16,1.83,1.18),Vector3(-2.98,2.18,1.18),Vector3(.41,2.18,1.18),Vector3(.61,1.97,1.18),Vector3(.61,1.18,1.18)])
	for i in range(1,knots.size()):
		leo.band(hose,knots[i-1],knots[i],.111,"30354b")
		leo.oval(hose,knots[i],Vector3.ONE*.15,"f2bd59")
	for i in 7: leo.band(hose,Vector3(-2.62+.5*i,2.18,1.18),Vector3(-2.62+.5*i,2.04,.64),.046,"a7886a")
	leo.oval(hose,Vector3(.61,1.18,1.18),Vector3(.58,.58,.17),"c88435")
	leo.oval(hose,Vector3(.61,1.18,1.27),Vector3(.457,.457,.1),"fff3cf")
	leo.band(hose,Vector3(.61,1.18,1.33),Vector3(.74,1.32,1.33),.033,"c63737")
	# Harbor pilings, moored skiffs and the distant warehouses.
	for i in range(-5,6):
		var h := 1.75+sin(i*7.)
		box(pier,Vector3(i*3,h*.5-.42,-11),Vector3(2.93,h,2),"21374f")
		for k in 3: box(pier,Vector3(i*3+k*.6-.6,h-.98,-9.97),Vector3(.3,.36,.045),"ffe0a1")
	for px in [-5.,1.,8.]:
		leo.oval(pier,Vector3(px,-.38,-6.),Vector3(3.2,1.24,1.45),"a94d33")
		box(pier,Vector3(px,1.,-6.),Vector3(.085,2.8,.091),"ccad7c")
		box(pier,Vector3(px+.41,2.15,-6.),Vector3(.8,.46,.053),"f3ab3d")
	pier.add_child(bay_light)
	bay_light.position = Vector3(3,3,.57)
	bay_light.light_color = Color("ff934c")
	bay_light.omni_range = 7
	bay_light.light_energy = 2.
