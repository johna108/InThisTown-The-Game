extends Control

signal selected(index:int)
const BACKDROP_PATH := "res://shared/art/menu_backdrop.png"
const STORY_PATHS:Array[String] = [
	"res://shared/art/story_curfew.png",
	"res://shared/art/story_watch.png",
	"res://shared/art/story_lost.png",
	"res://shared/art/story_jars.png"
]
const STORY_ACCENTS:Array[Color] = [
	Color("ffcf72"),
	Color("ffe29a"),
	Color("5ed6d2"),
	Color("ffabbc")
]
const STORY_LIPS:Array[Color] = [
	Color("bf822c"),
	Color("b98c3a"),
	Color("2b8486"),
	Color("be5f75")
]
const MOTE_PALETTES := {
	-1: [Color("ffcf72"), Color("ffe9b5")],
	0: [Color("ffcf72"), Color("98efff")],
	1: [Color("ffe5a0"), Color("b8d9f0")],
	2: [Color("ffd97d"), Color("5ad1ce")],
	3: [Color("ff9eb5"), Color("c6aeff"), Color("98efff"), Color("ffcf72")]
}
const STORY_SYNOPSES:Array[String] = [
	"Get home before nine. Someone in your coat\nis already there.",
	"A short prologue at the lighthouse.\nOne beam, two calls for help.",
	"Whistle for anything you lose.\nJust make sure nobody is wearing it.",
	"Bottle your anger before the truck comes.\nFind out why Milo stopped fighting back."
]

var buttons:Array[Button] = []
var eyebrow := Label.new()
var heading := Label.new()
var cursor := 0
var page := "home"
var detail := Label.new()
var home_art:Texture2D
var story_art:Array[Texture2D] = []
var bg_prev:Texture2D
var bg_cur:Texture2D
var bg_blend := 1.0
var page_t := 1.0
var detail_t := 1.0
var live_t := 0.0
var shown_story := 0
var active_theme := -1
var btn_x:Array[float] = [0., 0., 0., 0., 0.]
var base_y:Array[float] = [308., 384., 460., 536., 612.]
var eyebrow_base := Vector2(98, 130)
var heading_base := Vector2(96, 178)
var active_style:StyleBoxFlat
var idle_style:StyleBoxFlat
var detail_style:StyleBoxFlat
var scrim_tex:GradientTexture2D
var motes:Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func load_tex(path:String) -> Texture2D:
	if ResourceLoader.exists(path,"Texture2D"):
		var res := load(path)
		if res is Texture2D: return res
	var img := Image.load_from_file(path)
	return ImageTexture.create_from_image(img) if img else null

func block_style(bg:String,border:String,lip:String,radius:int=14,lip_y:int=6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(bg)
	s.border_color = Color(border)
	s.set_border_width_all(3)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(lip)
	s.shadow_size = 0
	s.shadow_offset = Vector2(0,lip_y)
	s.content_margin_left = 26
	s.content_margin_right = 22
	return s

func style_display(l:Label,font:Font,color:String,outline_sz:int,shadow_off:Vector2,shadow_sz:int) -> void:
	l.add_theme_font_override("font",font)
	l.add_theme_color_override("font_color",Color(color))
	l.add_theme_constant_override("outline_size",outline_sz)
	l.add_theme_color_override("font_outline_color",Color("091120"))
	l.add_theme_color_override("font_shadow_color",Color("091120"))
	l.add_theme_constant_override("shadow_offset_x",int(shadow_off.x))
	l.add_theme_constant_override("shadow_offset_y",int(shadow_off.y))
	l.add_theme_constant_override("shadow_outline_size",shadow_sz)

func init_motes() -> void:
	rng.seed = 409
	motes.clear()
	for i in 30:
		motes.append({
			"x": rng.randf_range(0., 1280.),
			"y": rng.randf_range(0., 720.),
			"vx": rng.randf_range(-10., 16.),
			"vy": rng.randf_range(-24., -8.),
			"r": rng.randf_range(1.6, 4.4),
			"phase": rng.randf_range(0., TAU),
			"color_idx": i
		})

func switch_backdrop(next:Texture2D,theme:int) -> void:
	if next == null: return
	active_theme = theme
	if bg_cur == null:
		bg_cur = next
		bg_prev = next
		bg_blend = 1.0
		return
	if next == bg_cur: return
	bg_prev = bg_cur
	bg_cur = next
	bg_blend = 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home_art = load_tex(BACKDROP_PATH)
	for path:String in STORY_PATHS:
		story_art.append(load_tex(path))
	bg_cur = home_art
	bg_prev = home_art
	bg_blend = 1.0
	init_motes()
	scrim_tex = GradientTexture2D.new()
	scrim_tex.width = 256
	scrim_tex.height = 1
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.25, 0.65, 1.0])
	grad.colors = PackedColorArray([Color(.024,.055,.11,.86), Color(.024,.055,.11,.82), Color(.024,.055,.11,.36), Color(.024,.055,.11,0.0)])
	scrim_tex.gradient = grad
	active_style = block_style("ffcf72","0c1628","bf822c")
	idle_style = block_style("182e4aeb","82a6c6a6","081121")
	detail_style = block_style("0e1b30dc","82a6c678","081121",12,4)
	detail_style.border_width_left = 2
	detail_style.border_width_top = 2
	detail_style.border_width_right = 2
	detail_style.border_width_bottom = 2
	detail_style.content_margin_left = 18
	detail_style.content_margin_right = 18
	detail_style.content_margin_top = 12
	detail_style.content_margin_bottom = 12
	var block_font := SystemFont.new()
	block_font.font_names = PackedStringArray(["Berlin Sans FB","Berlin Sans FB Demi","Arial Rounded MT Bold","Segoe UI Black"])
	block_font.font_weight = 700
	var body_font := SystemFont.new()
	body_font.font_names = PackedStringArray(["Segoe UI","Bahnschrift","Arial"])
	body_font.font_weight = 600
	add_child(eyebrow)
	style_display(eyebrow,block_font,"ffcf72",11,Vector2(4,4),10)
	add_child(heading)
	style_display(heading,block_font,"fff8e8",14,Vector2(5,5),12)
	add_child(detail)
	detail.position = Vector2(100,584)
	detail.size = Vector2(444,76)
	detail.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	detail.add_theme_font_override("font",body_font)
	detail.add_theme_color_override("font_color",Color("e6f0f6"))
	detail.add_theme_font_size_override("font_size",17)
	detail.add_theme_stylebox_override("normal",detail_style)
	detail.hide()
	for i in 5:
		var b := Button.new()
		add_child(b)
		buttons.append(b)
		b.position = Vector2(100,308+i*76)
		b.size = Vector2(316,56)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		b.add_theme_font_override("font",block_font)
		b.add_theme_font_size_override("font_size",24)
		b.mouse_entered.connect(highlight.bind(i))
		b.pressed.connect(select.bind(i))

func show_page(id:String,items:Array[String],initial:int=0) -> void:
	var changed := page != id
	page = id
	match id:
		"home":
			eyebrow.text = "IN THIS"
			eyebrow_base = Vector2(98,130)
			eyebrow.add_theme_font_size_override("font_size",46)
			heading.text = "TOWN"
			heading_base = Vector2(96,178)
			heading.add_theme_font_size_override("font_size",84)
			switch_backdrop(home_art,-1)
		"stories":
			eyebrow.text = "IN THIS TOWN"
			eyebrow_base = Vector2(100,82)
			eyebrow.add_theme_font_size_override("font_size",24)
			heading.text = "SELECT STORY"
			heading_base = Vector2(98,112)
			heading.add_theme_font_size_override("font_size",58)
		"options":
			eyebrow.text = "IN THIS TOWN"
			eyebrow_base = Vector2(100,130)
			eyebrow.add_theme_font_size_override("font_size",26)
			heading.text = "OPTIONS"
			heading_base = Vector2(98,164)
			heading.add_theme_font_size_override("font_size",68)
			switch_backdrop(home_art,-1)
	var is_stories := id=="stories"
	for i in buttons.size():
		var b := buttons[i]
		b.visible = i<items.size()
		base_y[i] = (214. if is_stories else 308.)+i*(66. if is_stories else 76.)
		b.position = Vector2(100,base_y[i])
		b.size = Vector2(368 if is_stories else 316,52 if is_stories else 56)
		b.add_theme_font_size_override("font_size",22 if is_stories else 24)
		if i<items.size(): b.text = items[i].to_upper()
	if changed:
		page_t = 0.0
	else:
		page_t = 1.0
	eyebrow.position = eyebrow_base
	heading.position = heading_base
	show()
	highlight(initial)

func highlight(i:int) -> void:
	var moved := i != cursor
	cursor = i
	if page == "stories":
		if i < story_art.size():
			shown_story = i
			switch_backdrop(story_art[i],i)
		elif shown_story < story_art.size():
			switch_backdrop(story_art[shown_story],shown_story)
		active_style.bg_color = STORY_ACCENTS[shown_story]
		active_style.shadow_color = STORY_LIPS[shown_story]
		detail_style.border_color = STORY_ACCENTS[shown_story]
		detail_style.border_color.a = 0.72
		eyebrow.add_theme_color_override("font_color",STORY_ACCENTS[shown_story])
	else:
		active_style.bg_color = Color("ffcf72")
		active_style.shadow_color = Color("bf822c")
		eyebrow.add_theme_color_override("font_color",Color("ffcf72"))
	for j in buttons.size():
		var b := buttons[j]
		var active := i==j
		var box := active_style if active else idle_style
		for key in ["normal","hover","pressed","focus"]:
			b.add_theme_stylebox_override(key,box)
		for key in ["font_color","font_hover_color","font_pressed_color"]:
			b.add_theme_color_override(key,Color("0f192c") if active else Color("f2f6fa"))
		b.add_theme_constant_override("outline_size",0 if active else 5)
		b.add_theme_color_override("font_outline_color",Color("091120"))
	var next_detail := ""
	if page=="stories" and i<STORY_SYNOPSES.size():
		next_detail = STORY_SYNOPSES[i]
	if next_detail != detail.text or moved:
		detail_t = 0.0
	detail.text = next_detail
	detail.visible = not detail.text.is_empty()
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

func _process(dt:float) -> void:
	if not visible: return
	live_t += dt
	bg_blend = minf(1.0, bg_blend + dt / 0.44)
	page_t = minf(1.0, page_t + dt / 0.36)
	detail_t = minf(1.0, detail_t + dt / 0.28)
	var ease_page := 1.0 - pow(1.0 - page_t, 3.0)
	var head_off := (1.0 - ease_page) * -32.0
	eyebrow.position = eyebrow_base + Vector2(head_off, 0.0)
	heading.position = heading_base + Vector2(head_off * 1.15, 0.0)
	eyebrow.modulate.a = ease_page
	heading.modulate.a = ease_page
	var rate := 1.0 - exp(-15.0 * dt)
	for i in buttons.size():
		var b := buttons[i]
		if not b.visible: continue
		var target_x := 14.0 if i == cursor else 0.0
		btn_x[i] = lerpf(btn_x[i], target_x, rate)
		var local_p := clampf((page_t - i * 0.06) / 0.72, 0.0, 1.0)
		var ease_b := 1.0 - pow(1.0 - local_p, 3.0)
		var lift := -2.0 if i == cursor else 0.0
		b.position = Vector2(100.0 + btn_x[i] - (1.0 - ease_b) * 38.0, base_y[i] + lift)
		b.modulate.a = ease_b
	if detail.visible:
		var ease_d := 1.0 - pow(1.0 - detail_t, 3.0)
		detail.position = Vector2(100.0, 584.0 + (1.0 - ease_d) * 14.0)
		detail.modulate.a = ease_d * ease_page
	for m:Dictionary in motes:
		var drift_x:float = 18.0 if active_theme == 1 else 0.0
		m.x = fposmod(float(m.x) + (float(m.vx) + drift_x) * dt, 1280.0)
		m.y = fposmod(float(m.y) + float(m.vy) * dt, 720.0)
	queue_redraw()

func draw_ken_burns(tex:Texture2D,alpha:float,zoom_extra:float,pan_dir:float) -> void:
	if tex == null or alpha <= 0.002: return
	var zoom := 1.032 + 0.022 * sin(live_t * 0.36) + zoom_extra
	var draw_size := Vector2(1280.0, 720.0) * zoom
	var slack := draw_size - Vector2(1280.0, 720.0)
	var pan_x := (0.5 + 0.28 * sin(live_t * 0.24 + pan_dir)) * slack.x
	var pan_y := (0.5 + 0.24 * cos(live_t * 0.29 + pan_dir)) * slack.y
	draw_texture_rect(tex, Rect2(-Vector2(pan_x, pan_y), draw_size), false, Color(1, 1, 1, alpha))

func _draw() -> void:
	var scale_factor := size/Vector2(1280,720)
	draw_set_transform(Vector2.ZERO,0,scale_factor)
	var ease_bg := 1.0 - pow(1.0 - bg_blend, 3.0)
	if bg_cur == null:
		draw_rect(Rect2(0,0,1280,720),Color("101e39"))
	else:
		if ease_bg < 1.0 and bg_prev != null and bg_prev != bg_cur:
			draw_ken_burns(bg_prev, 1.0, 0.0, 0.0)
		draw_ken_burns(bg_cur, ease_bg, (1.0 - ease_bg) * 0.055, float(active_theme + 2) * 1.1)
	if active_theme == 1:
		var pulse := 0.045 + 0.035 * sin(live_t * 1.4)
		for r in 3:
			draw_circle(Vector2(832, 168), 64.0 + r * 58.0, Color(1.0, 0.87, 0.56, pulse * (1.0 - r * 0.28)))
	draw_texture_rect(scrim_tex, Rect2(0, 0, 760, 720), false)
	var palette:Array = MOTE_PALETTES[active_theme] if MOTE_PALETTES.has(active_theme) else MOTE_PALETTES[-1]
	for m:Dictionary in motes:
		var twinkle := 0.45 + 0.55 * sin(live_t * 1.9 + float(m.phase))
		var col:Color = palette[int(m.color_idx) % palette.size()]
		var alpha := (0.48 if active_theme == 3 else 0.34) * twinkle
		var pos := Vector2(float(m.x), float(m.y))
		draw_circle(pos, float(m.r) * 2.1, Color(col.r, col.g, col.b, alpha * 0.25))
		draw_circle(pos, float(m.r) * 0.85, Color(col.r, col.g, col.b, alpha))
