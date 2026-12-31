extends "res://shared/scripts/hero.gd"
var shopper := false
var route:Array[Vector3] = []
var index := 0
var delay := 0.
var room:Transform3D
var done := false

func paint(c:String) -> Material:
	var palette := {RED:"d69f2a" if shopper else "36706e",HEM:"784825" if shopper else "203c50",SKIN:"82472d" if shopper else "e8a377",HAIR:"261a17" if shopper else "9f4b28","603323":"271e16" if shopper else "ad5426",TEAL:"834a33"}
	return super(palette.get(c,c))

func _ready() -> void:
	super()
	if shopper:
		oval(head,Vector3(0,.331,0),Vector3(.8,.32,.71),NAVY)
		box(head,Vector3(0,.286,-.345),Vector3(.59,.048,.331),.023,NAVY)
	else:
		pack.hide()
		oval(head,Vector3(0,.291,.309),Vector3(.332,.383,.376),HAIR)
		box(chest,Vector3(0,.509,-.206),Vector3(.69,.172,.18),.081,"edac5c")
	scale = Vector3.ONE*(.91 if shopper else 1.02)

func configure(entry:Dictionary) -> void:
	room = entry.base
	var x:float = entry.offset
	var s := -1. if shopper else 1.
	route = [Vector3(s*5.96,.06,5 if shopper else 9),Vector3(s*5.94,.06,15.2),Vector3(s*5.86,.06,18.7),
		room*Vector3(x,.06,3.85),room*Vector3(x,.06,1.93),
		room*Vector3(x,.04,-2.51),room*Vector3(x,.04,-5.3),
		room*Vector3(.03 if shopper else -1.62,.04,-6.05)]
	restart()

func restart() -> void:
	done = false
	index = 1
	delay = 1. if shopper else 4.
	position = route[0]
	rotation.y = PI
	reset_physics_interpolation()

func tick(dt:float,visitor:Vector3) -> void:
	var v := Vector3.ZERO
	delay -= dt
	if not done and delay<=0:
		var next := position.move_toward(route[index],dt*(2.45 if shopper else 2.12))
		if next.distance_to(visitor)>.91 or next.distance_to(visitor)>position.distance_to(visitor):
			v = (next-position)/dt
			position = next
			rotation.y = lerp_angle(rotation.y,atan2(-v.x,-v.z),1.-exp(-10.*dt))
			if position.is_equal_approx(route[index]):
				index += 1
				if index==4: delay = 1.4
				done = index==route.size()
	elif done:
		rotation.y = lerp_angle(rotation.y,room.basis.get_euler().y,1.-exp(-5.*dt))
	animate(dt,v,true)
	if done:
		arms[1].rotation.x = .42+.26*sin(elapsed*2.4)
		head.rotation.y = .28*sin(elapsed*1.24)
	elif delay>0:
		head.rotation.y = .64*sin(elapsed*1.8)

