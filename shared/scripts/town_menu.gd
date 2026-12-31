extends Control

signal selected(index:int)
var buttons:Array[Button] = []
var heading := Label.new()
var cursor := 0
var page := "home"
var detail := Label.new()
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Georgia","Times New Roman"])
	add_child(heading)
	heading.position = Vector2(108,155)
	heading.add_theme_font_override("font",serif)
	heading.modulate = Color("fff2d9")
	add_child(detail)
	detail.position = Vector2(116,628)
	detail.modulate = Color("bed4de")
	detail.add_theme_font_size_override("font_size",19)
	for i in 5:
		var b := Button.new()
		add_child(b)
		buttons.append(b)
		b.position = Vector2(86,318+i*62)
		b.size = Vector2(406,56)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_size_override("font_size",26)
		for key in ["normal","hover","pressed"]:
			b.add_theme_stylebox_override(key,StyleBoxEmpty.new())
		b.mouse_entered.connect(highlight.bind(i))
		b.pressed.connect(select.bind(i))

func show_page(id:String,items:Array[String],initial:int=0) -> void:
	page = id
	heading.text = {"home":"In This Town","stories":"Select Story","options":"Options"}[id]
	heading.add_theme_font_size_override("font_size",86 if id=="home" else 72)
	for i in buttons.size():
		buttons[i].visible = i<items.size()
		if i<items.size(): buttons[i].text = items[i]
	show()
	highlight(initial)

func highlight(i:int) -> void:
	cursor = i
	for j in buttons.size():
		var b := buttons[j]
		b.position.x = 128 if i==j else 114
		for key in ["font_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(key,Color("ffce83") if i==j else Color("d4e2e9"))
	detail.text = ""
	if page=="stories" and i==3:
		detail.text = "Bottle your anger before the truck comes.\nFind out why Milo stopped fighting back."
	elif page=="stories" and i<3:
		detail.text = ["Get home before nine. Someone in your coat\nis already there.","A short prologue at the lighthouse.\nOne beam, two calls for help.","Whistle for anything you lose.\nJust make sure nobody is wearing it."][i]
	queue_redraw()

func select(i:int) -> void:
	selected.emit(i)

func navigate(event:InputEvent) -> void:
	var count := 5 if page=="stories" else 3
	if event.is_action_pressed("ui_cancel"):
		if page!="home": select(count-1)
	elif event.is_action_pressed("ui_accept"): select(cursor)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_right"): highlight((cursor+1)%count)
	elif event.is_action_pressed("ui_up") or event.is_action_pressed("ui_left"): highlight((cursor+count-1)%count)

func shape(points:Array[Vector2],ink:String) -> void:
	draw_colored_polygon(PackedVector2Array(points),Color(ink))

func _draw() -> void:
	rng.seed = 781
	var scale_factor := size/Vector2(1280,720)
	draw_set_transform(Vector2.ZERO,0,scale_factor)
	for y in 720:
		var sky := Color("101e39").lerp(Color("54839a"),smoothstep(0,420,y))
		sky = sky.lerp(Color("edac87"),smoothstep(340,464,y))
		if y>=465: sky = Color("36617b").lerp(Color("08182a"),(y-465)/255.)
		draw_rect(Rect2(0,y,1280,1.1),sky)
	for i in 135:
		draw_circle(Vector2(rng.randf_range(0,1280),rng.randf_range(0,325)),rng.randf_range(.4,1.4),Color("fff5da99"))
	var moon := Vector2(866,184)
	for r in 24: draw_circle(moon,57+r*4,Color("ffe8bd04"))
	draw_circle(moon,56,Color("ffedc9"),true,-1,true)
	for i in 350:
		var y := rng.randf_range(466,720)
		var x := rng.randfn(866,28+(y-465)*.19)
		draw_rect(Rect2(x,y,rng.randf_range(3,39),1.5),Color("ffdfab54"))
	for k in 2:
		var ridge:Array[Vector2] = [Vector2(0,466)]
		for x in range(0,1281,8):
			ridge.append(Vector2(x,minf(461.,379+k*40+34*sin(x*.011+k)+17*sin(x*.024)+rng.randf_range(-4,4))))
		ridge.append(Vector2(1280,466))
		shape(ridge,["425b72","273d57"][k])
	shape([Vector2(1093,270),Vector2(614,245),Vector2(630,366)],"ffdfa126")
	shape([Vector2(1055,426),Vector2(1080,281),Vector2(1107,281),Vector2(1131,426)],"dfb997")
	shape([Vector2(1097,281),Vector2(1107,281),Vector2(1131,426),Vector2(1106,426)],"755568")
	draw_rect(Rect2(1074,251,39,33),Color("152438"))
	draw_rect(Rect2(1079,257,29,20),Color("ffe39c"))
	draw_rect(Rect2(1066,280,55,7),Color("0a192b"))
	shape([Vector2(1067,253),Vector2(1093,233),Vector2(1120,253)],"102036")
	draw_line(Vector2(1093,240),Vector2(1093,219),Color("102036"),3)
	for i in 3: draw_rect(Rect2(1086,308+32*i,7,13),Color("263249"))
	shape([Vector2(903,475),Vector2(1014,409),Vector2(1135,396),Vector2(1280,348),Vector2(1280,490)],"13243a")
	for i in 18:
		var x := rng.randf_range(950,1280)
		var y := 466-(x-950)*.14+rng.randf_range(-16,15)
		draw_rect(Rect2(x,y-24,36,32),Color("16273d"))
		shape([Vector2(x-5,y-24),Vector2(x+18,y-43),Vector2(x+41,y-24)],"0d192c")
		for j in 3:
			if rng.randf()>.35: draw_rect(Rect2(x+5+10*j,y-17,5,9),Color("ffc17b"))
	shape([Vector2(0,345),Vector2(810,720),Vector2(0,720)],"091827")
	for x in range(0,805,13):
		var base := 355+x*.46
		var h := rng.randf_range(50,223)
		for j in 4:
			var top := base-h+j*h*.18
			var w := h*(.09+j*.035)
			shape([Vector2(x-w,top+h*.5),Vector2(x,top),Vector2(x+w,top+h*.5)],"091827")
	for x in 850:
		draw_rect(Rect2(x,0,1.1,720),Color(.025,.068,.124,.95*(1.-smoothstep(240,850,x))))
	draw_line(Vector2(115,287),Vector2(536,287),Color("edcb935e"),1)
	var cy := 346+62*cursor
	shape([Vector2(98,cy),Vector2(105,cy-7),Vector2(112,cy),Vector2(105,cy+7)],"ffce83")
