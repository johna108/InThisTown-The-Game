extends Control

signal solved
signal pulse
signal missed

var tuning := false
var age := 0.
var first := -1.
var count := 0
var recovery := 0.
var success := false
var assisted := false
var target := 0.66
const ICE := Color("98efff")
const GOLD := Color("ffcf72")
const INK := Color("101c32")
const RED := Color("ff7768")

func _ready() -> void:
	position = Vector2(640,513)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()

func begin(radio:bool,help:bool) -> void:
	position.y = 141 if radio else 513
	tuning = radio
	assisted = help
	first = -1.
	count = 0
	age = 0.
	recovery = 0.
	success = false
	target = .66
	show()
	queue_redraw()

func cursor() -> float:
	return .5-.5*cos(age*2.25)

func demo() -> float:
	return fmod(age,3.6)

func lit() -> bool:
	if tuning or first>=0. or recovery>0.: return false
	var time := demo()
	for beat:float in [.22,.73,1.97]:
		if time>=beat and time<beat+.23: return true
	return false

func fail() -> void:
	first = -1.
	count = 0
	recovery = .55
	assisted = true
	missed.emit()

func press() -> void:
	if recovery>0. or success: return
	if tuning:
		if absf(cursor()-target)>(.155 if assisted else .105):
			fail()
			return
		count+=1
		target = .29
		success = count==2
	else:
		if first<0.:
			first = age
		else:
			var delta := age-first
			if (count==1 and (delta<.14 or delta>.98)) or (count==2 and (delta<1.28 or delta>2.85)):
				fail()
				return
		count+=1
		success = count==3
	pulse.emit()
	if success: recovery = .72
	queue_redraw()

func tick(dt:float) -> void:
	age+=dt
	if recovery>0.:
		recovery = maxf(0.,recovery-dt)
		if recovery==0.:
			if success:
				hide()
				solved.emit()
				return
			age = 0.
	elif first>=0. and age-first>(.98 if count==1 else 2.85):
		fail()
	queue_redraw()

func panel(rect:Rect2,color:Color,radius:int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func _draw() -> void:
	var failed := recovery>0. and not success
	var accent := RED if failed else ICE if success else GOLD
	panel(Rect2(-201,-42,402,84),INK,24)
	var ready := false
	if tuning:
		var width := 42. if assisted else 29.
		var offset := -107.+target*276.
		ready = absf(cursor()-target)*276.<width
		panel(Rect2(offset-width,-25,width*2,50),Color("276474"),9)
		for i in 47:
			var x := -107.+i*6.
			var h := 4.+absf(sin(i*1.7+age*4.))*18.*exp(-absf(x-offset)*.028)
			draw_line(Vector2(x,-h),Vector2(x,h),ICE if absf(x-offset)<width else Color("839aba"),3.)
		var needle := -107.+cursor()*276.
		draw_line(Vector2(needle,-29),Vector2(needle,29),accent,5.)
		for i in 2: draw_circle(Vector2(-174+i*19,-29),4.,ICE if count>i else Color("58728a"))
	else:
		var t := age-first
		ready = lit() or (count==1 and t>=.14 and t<.98) or (count==2 and t>=1.28 and t<=2.85)
		draw_line(Vector2(-89,0),Vector2(153,0),Color("49607b"),4.)
		for i in 3:
			var point := Vector2([-89.,-25.,153.][i],0.)
			var on := first<0. and absf(demo()-float([.33,.84,2.08][i]))<.13
			draw_circle(point,19.,INK)
			draw_arc(point,16.,0.,TAU,40,RED if failed else ICE if i<count else GOLD,3.,true)
			if on or i<count: draw_circle(point,11.,ICE if i<count else GOLD)
		if first>=0. and not success:
			var x := -89.+minf(t/1.97,1.)*242.
			draw_circle(Vector2(x,26),5.,ICE)
	var key := Vector2(-151,3 if ready else 0)
	panel(Rect2(key-Vector2(22,22),Vector2(44,44)),accent if ready or failed else Color("fffaec"),12)
	draw_string(ThemeDB.fallback_font,key+Vector2(-8,8),"E",HORIZONTAL_ALIGNMENT_LEFT,-1,23,INK)
