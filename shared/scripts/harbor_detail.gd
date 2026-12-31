extends "res://shared/scripts/harbor.gd"

func shrub(p:Vector3,r:float,flower:bool) -> void:
	var palette := ["17392e","386337","49713d","698343","244e32"]
	for i in 28:
		var a := i*2.39996
		var k := sqrt(i/28.)
		var stem := p + Vector3(cos(a)*k,.73*(1.-k*k),sin(a)*k)*r
		var leaf := rng.randf_range(.17,.37)*r
		part(stem,Vector3(leaf*1.5,leaf*.64,leaf*2),palette[i%5],1,Vector3(k*.73,-a+PI/2,k*.27))
		if flower and i%5==0:
			var color:String = ["c64764","ef6684","fa99a8","af91ef","d3bbf4"][i%3+int(p.z>24)*2]
			for j in 14:
				var h := j*2.39996
				var petal := Vector3(cos(h)*.17*sqrt(j/14.),.19-.009*j,sin(h)*.17*sqrt(j/14.))
				ball(stem+(petal+Vector3.UP*.22)*r,Vector3.ONE*.134*r,color)

func tree(p:Vector3) -> void:
	prop("Elm",p,rng.randf()*TAU,Vector3.ONE*rng.randf_range(.94,1.16))

func waterfront() -> void:
	for x in range(-18,19,2):
		b(x,.68,-39.25,.18,1.36,.18,"554237")
		b(x,1.38,-39.25,.23,.07,.23,CREAM)
	for y in [.48,1.08]: b(0,y,-39.25,38,.09,.1,"473a33")
	wall(Vector3(0,.62,-39.25),Vector3(38,1.25,.14))
	for i in 15:
		b(-1.21+i*.17,.58,-35.5,.15,1.17,.12,"2268a1")
	for s in [-1,1]:
		b(s*1.42,.84,-35.5,.26,1.68,.26,CREAM)
		b(s*1.42,1.79,-35.5,.22,.26,.22,GOLD,0,true)
	for y in [.23,.96]: b(0,y,-35.39,2.56,.13,.09,"194775")
	b(0,.8,-35.3,.68,.39,.07,INK)
	sign_at(Vector3(0,.8,-35.24),"12",.0032)
	wall(Vector3(0,.6,-35.5),Vector3(3,1.2,.19))
	light(Vector3(0,1.85,-34.85),3.5,5)
	# Keep the kitchen path clear between the two runs of fence.
	for span:Vector2 in [Vector2(-9.1,-4.52),Vector2(-2.38,-1.58)]:
		var width := span.y-span.x
		var center := (span.x+span.y)*.5
		var count := ceili(width/.28)
		for j in count:
			b(span.x+(j+.5)*width/count,.55,-35.5,.17,1.1,.13,CREAM)
		b(center,.78,-35.51,width,.12,.15,CREAM)
		wall(Vector3(center,.51,-35.5),Vector3(width,1.04,.18))
	for i in 38:
		var x := rng.randf_range(-56,58)
		var z := rng.randf_range(-82,-47)
		if abs(x)<8: continue
		ball(Vector3(x,-1.8,z),Vector3(6,4.9,5),"293a4a")

func detail_front(shop:bool) -> void:
	for s in [-1,1]:
		b(s*2.48,3.62,.37,.035,.27,.019,INK)
		for j in 8:
			b(s*2.48+(j-3.5)*.209,3.45,.38,.191,.279,.38,"884631")
		for k in range(-2,3): shrub(Vector3(s*2.48+k*.32,3.58,.39),.34,true)
	if shop:
		for i in [-2,0,2]:
			rod(Vector3(i,4.16,1.84),Vector3(i,4.77,2.39),.058,INK)
			rod(Vector3(i,4.77,2.39),Vector3(i,4.68,2.59),.056,INK)
			part(Vector3(i,4.58,2.59),Vector3(.42,.2,.42),INK,3)
			ball(Vector3(i,4.46,2.59),Vector3(.25,.12,.25),"ffda93",true)
			light(Vector3(i,4.37,2.61),1.6,2.6)
		b(0,.029,1.4,8.9,.057,2.8,"827368")
		for i in 11: b(-4+i*.8,.06,1.4,.017,.01,2.79,"4a423f")
		for s in [-1,1]:
			for j in 3:
				part(Vector3(s*3.6,.21+j*.135,1.28),Vector3(.75+j*.07,.146,.75+j*.07),"78462b",2)
			shrub(Vector3(s*3.6,.63,1.28),.63,true)
		b(-.64,1.01,1.62,.38,.26,.4,"bc864b")
		for j in 5: b(-.8+.08*j,1.01,1.833,.022,.29,.026,"543022")
	else:
		for s in [-1,1]:
			for k in range(4): shrub(Vector3(s*(1.61+k*.77),.29,1.45),.55,true)

func _ready() -> void:
	super()
	rng.seed = 2345
	waterfront()
	prop("SeasideBench",Vector3(6.5,.03,-34),-2.46)
	wall(Vector3(6.5,.42,-34),Vector3(1.88,.83,1.36))
	for s in [-1,1]:
		for i in 6:
			prop("Elm",Vector3(s*(16+i%2*3),-.24,29-i*11),i*.88,Vector3.ONE*1.41)
		b(s*18.7,1.18,0,.24,2.36,80,"523e33")
		for z in [-24,-12,3,15,26]:
			prop("Hydrangea",Vector3(s*7.26,.03,z),s*PI/2,Vector3.ONE*1.51)
	light(Vector3(-6.9,2.8,21.8),4.5,5)
	light(Vector3(7.75,2.6,22.3),4.2,5)
	frame = Transform3D(Basis(Vector3.UP,1.02),Vector3(-9.8,0,20))
	detail_front(true)
	frame = Transform3D(Basis(Vector3.UP,-1.02),Vector3(9.8,0,20))
	detail_front(false)
	frame = Transform3D.IDENTITY
	for s in [-1,1]:
		for z in [29,14,7,-10,-23,-36]: tree(Vector3(s*10.45,0,z))
		for i in 6:
			prop("Hydrangea",Vector3(s*6.6,.025,24.12+i*1.14),PI/2+rng.randf_range(-.14,.14),Vector3.ONE*rng.randf_range(.85,1.13))
		for j in 3:
			b(s*4.52,.071,18+j*.094,.25,.018,.057,INK)
		for i in 12:
			var z := 29-i*5
			b(s*4.53,.068,z,.24,.012,.031,"463c3a")
		for j in 8:
			b(s*(3.55+j*.102),.011,24,.048,.016,.64,INK)
	build_batches()

