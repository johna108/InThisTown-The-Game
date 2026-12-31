extends Control

const INK := Color("112133f5")
const GOLD := Color("ffdb75")
var panel := StyleBoxFlat.new()
var cap := StyleBoxFlat.new()
var parts := PackedStringArray()
var strength := 0.
var amount := 0.
var point := 0.

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.bg_color = INK
	panel.set_corner_radius_all(12)
	panel.shadow_size = 5
	panel.shadow_color = Color(0,0,0,.32)
	cap.bg_color = GOLD
	cap.set_corner_radius_all(6)
	hide()

func width_of(value:String) -> float:
	return get_theme_default_font().get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x

func dismiss() -> void:
	strength = 0.
	parts.clear()
	hide()

func track(dt:float,cam:Camera3D,target:Vector3,items:PackedStringArray) -> void:
	if items.is_empty() or cam.is_position_behind(target):
		present(dt,Vector2.ZERO,[],0.)
		return
	var anchor := cam.unproject_position(target)
	if not get_viewport_rect().has_point(anchor):
		dismiss()
		return
	present(dt,anchor,items,0.)

# Alternating key and action labels. Project after the camera has taken its shot.
func present(dt:float,anchor:Vector2,items:PackedStringArray,progress:float) -> void:
	if items.is_empty():
		strength = move_toward(strength,0.,dt*10.)
	elif items!=parts:
		parts = items
		strength = .05
		var width := 0.
		for i in range(0,parts.size(),2):
			width += maxf(34,width_of(parts[i])+18)+width_of(parts[i+1])+36
		size = Vector2(width,50)
	else:
		strength = move_toward(strength,1.,dt*4.5)
	visible = strength>0
	if not visible: return
	modulate.a = smoothstep(0,1,strength)
	if not items.is_empty():
		var bounds := get_viewport_rect().size
		position.x = clampf(anchor.x-size.x*.5,18,bounds.x-size.x-18)
		position.y = bounds.y-66 if parts[0]=="Enter" else clampf(anchor.y-72+8*(1-modulate.a),18,bounds.y-218)
		point = clampf(anchor.x-position.x,16,size.x-16)
		amount = clampf(progress,0,1)
	queue_redraw()

func _draw() -> void:
	draw_style_box(panel,Rect2(Vector2.ZERO,size))
	if parts[0]!="Enter":
		draw_colored_polygon(PackedVector2Array([Vector2(point-8,49),Vector2(point+8,49),Vector2(point,58)]),INK)
	var font := get_theme_default_font()
	var x := 12.
	for i in range(0,parts.size(),2):
		var w := maxf(34,width_of(parts[i])+18)
		draw_style_box(cap,Rect2(x,8,w,34))
		draw_string(font,Vector2(x,32),parts[i],HORIZONTAL_ALIGNMENT_CENTER,w,20,INK)
		x += w+10
		draw_string(font,Vector2(x,32),parts[i+1],HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color.WHITE)
		x += width_of(parts[i+1])+26
	if amount>0:
		draw_rect(Rect2(10,46,(size.x-20)*amount,3),GOLD)
