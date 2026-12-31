extends Node3D
const B = preload("res://shared/scripts/blocks.gd")

@onready var player: CharacterBody3D = $Player
var door := Node3D.new()
var opened := false
var swing := 1.57
var hud := Label.new()
var prompt := Label.new()

func block(pos: Vector3, size: Vector3, color: String, solid := true, tilt := 0.0) -> MeshInstance3D:
	return B.box(self,pos,size,color,solid,tilt)

func sign_at(pos: Vector3, title: String) -> void:
	var label := Label3D.new()
	label.text = title
	label.font_size = 72
	label.pixel_size = .006
	label.outline_size = 12
	label.outline_modulate = Color("163548")
	add_child(label)
	label.position = pos

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,-34,0)
	sun.light_energy = .62
	sun.shadow_enabled = true
	sun.light_color = Color("ffe4c0")
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("a4dafa")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("e6efff")
	env.ambient_light_energy = .39
	world.environment = env
	add_child(world)
	block(Vector3(0,-.22,0),Vector3(40,.4,40),"77ae82")
	block(Vector3(0,-.1,0),Vector3(5,.2,36),"526178")
	for i in range(-8,9):
		block(Vector3(0,.006,i*2),Vector3(.11,.01,.85),"ffda79",false)
	for side in [-1,1]:
		block(Vector3(side*2.65,0,0),Vector3(.3,.12,36),"eee3ca")
		block(Vector3(side*19,1,0),Vector3(.3,2,38),"bc7755")
		block(Vector3(0,1,side*19),Vector3(38,2,.3),"bc7755")
		for i in range(-3,4):
			var p := Vector3(side*15,0,i*5)
			block(p+Vector3.UP,Vector3(.55,2,.55),"81544a")
			block(p+Vector3.UP*(3+i%2*.4),Vector3(3,3,3),"397965" if i%2 else "509460")
		for i in range(-2,3):
			block(Vector3(i*7,3,side*24),Vector3(6,6,6),"e8ae80" if i%2 else "7196ab")
			block(Vector3(i*7,6,side*24),Vector3(6.6,.55,6.6),"39435a")
			for j in [-1,1]:
				block(Vector3(i*7+j*1.5,4,side*20.96),Vector3(1.4,1.5,.12),"ffdc92",false)
	# Matched incline beneath the visible treads keeps the camera steady.
	for i in 10:
		var h := (i+1)*.2
		block(Vector3(-6,h/2,5.75-i*.5),Vector3(4,h,.5),"e5bc83" if i%2 else "d79761",false)
	var slope := block(Vector3(-6,.94,3.5),Vector3(4,.3,sqrt(29)),"ce8956",true,atan(.4))
	slope.visible = false
	block(Vector3(-6,1,-1),Vector3(4,2,4),"377c85")
	block(Vector3(-6,.85,-6),Vector3(4,.3,sqrt(40)),"479f9e",true,-atan(1.0/3))
	sign_at(Vector3(-6,2.65,1),"01   STAIRS")
	for i in 4:
		var h := .5+i*.35
		block(Vector3(6,h/2,5-i*3.6),Vector3(3,h,2),"c56347")
		block(Vector3(6,h,5-i*3.6),Vector3(3.04,.09,2.04),"ffca76")
	sign_at(Vector3(6,2,4),"02   JUMPS")
	for side in [-1,1]:
		block(Vector3(side*2.5,1.6,-5),Vector3(3,3.2,.4),"f1d4a3")
		block(Vector3(side*1.6,1.6,-9),Vector3(.35,3.2,8),"cb986c")
	block(Vector3(0,2.9,-5),Vector3(2,.6,.4),"f1d4a3")
	block(Vector3(0,3.3,-5),Vector3(8.4,.24,.9),"304256")
	sign_at(Vector3(0,3.85,-5),"03   CAMERA ALLEY")
	add_child(door)
	door.position = Vector3(-1,0,-5)
	B.box(door,Vector3(1,1.29,0),Vector3(1.98,2.58,.16),"217fa8",true)
	B.box(door,Vector3(1.72,1.1,.12),Vector3(.22,.13,.1),"ffd064")
	B.box(door,Vector3(1,1.87,.09),Vector3(1.35,.76,.03),"9adce3")
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := PanelContainer.new()
	canvas.add_child(panel)
	panel.position = Vector2(22,20)
	panel.add_child(hud)
	canvas.add_child(prompt)
	prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.position = Vector2(0,655)
	prompt.size.x = 1280
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size",20)
	prompt.add_theme_constant_override("outline_size",6)
	var reset := Button.new()
	reset.text = "  R   Reset  "
	reset.position = Vector2(1140,22)
	reset.focus_mode = Control.FOCUS_NONE
	reset.pressed.connect(player.reset)
	canvas.add_child(reset)

func near_door() -> bool:
	return player.position.distance_to(Vector3(0,0,-5)) < 2.5

func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and not event.echo and event.keycode == KEY_E and near_door():
		if not opened: swing = 1.57 if player.position.z >= -5 else -1.57
		opened = not opened

func _physics_process(dt: float) -> void:
	door.rotation.y = move_toward(door.rotation.y,swing if opened else 0.0,dt*3.6)
	var v := player.velocity
	hud.text = "   IN THIS TOWN    /    Gameplay Lab    \n   %.1f m/s     %s     %d FPS   " % [Vector2(v.x,v.z).length(),"Ground" if player.is_on_floor() else "Air",Engine.get_frames_per_second()]
	prompt.text = ("E    Close door" if opened else "E    Open door") if near_door() else "WASD   Move      Shift   Sprint      Space   Jump      Mouse   Orbit      Wheel   Zoom      Esc   Cursor"
