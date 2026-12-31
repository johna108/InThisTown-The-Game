extends Node
var surf := AudioStreamPlayer.new()
var feet := AudioStreamPlayer.new()
var toll := AudioStreamPlayer.new()
var latch := AudioStreamPlayer.new()
var samples:Array[AudioStream] = []
var muted := false
var stride := 0.
var last := -1
var previous := 90.
var airborne := false
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	for node in [surf,feet,toll,latch]: add_child(node)
	for i in 5: samples.append(load("res://shared/audio/coastal/step%d.wav"%i))
	var wave:AudioStreamWAV = preload("res://shared/audio/coastal/wash.wav").duplicate()
	wave.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wave.loop_end = wave.get_length()*wave.mix_rate
	surf.stream = wave
	surf.volume_db = -22
	if AudioServer.get_driver_name()!="Dummy": surf.play()
	latch.stream = preload("res://shared/audio/coastal/latch.wav")
	latch.volume_db = -14
	toll.stream = preload("res://shared/audio/coastal/toll.wav")
	toll.volume_db = -13

func _exit_tree() -> void:
	for node in [surf,feet,toll,latch]: node.stop()

func toggle() -> void:
	muted = not muted
	for node in [surf,feet,toll,latch]:
		node.stream_paused = muted

func reset() -> void:
	previous = 90.
	airborne = false
	stride = 0.
	for node in [feet,toll,latch]: node.stop()

func click() -> void:
	if not muted and AudioServer.get_driver_name()!="Dummy": latch.play()

func tick(dt:float,p:CharacterBody3D,left:float) -> void:
	if muted or AudioServer.get_driver_name()=="Dummy": return
	var near := smoothstep(-27.,35.,-p.position.z)
	surf.volume_db = lerpf(-19.,-9.,near)
	if left<=15 and previous>15: toll.play()
	previous = left
	var speed := Vector2(p.velocity.x,p.velocity.z).length()
	if not p.is_on_floor():
		airborne = airborne or p.velocity.y < -3.
		return
	stride += dt*speed
	if airborne or stride>lerpf(1.5,1.79,smoothstep(5.,8.,speed)):
		last = (last+rng.randi_range(1,4))%5
		feet.stream = samples[last]
		feet.pitch_scale = .73 if airborne else rng.randf_range(.93,1.08)
		feet.volume_db = -9 if airborne else -14
		feet.play()
		stride = 0.
		airborne = false

