extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	# Capture each stem before the muted master, using a real-time audio driver.
	AudioServer.set_bus_mute(0,true)
	var game := preload("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(game)
	var director:Node = game.director
	var captures:Array[AudioEffectCapture] = []
	for player:AudioStreamPlayer in [director.sound,director.score]:
		var bus := AudioServer.bus_count
		AudioServer.add_bus()
		player.bus = AudioServer.get_bus_name(bus)
		var capture := AudioEffectCapture.new()
		capture.buffer_length = 2.
		AudioServer.add_bus_effect(bus,capture)
		captures.append(capture)
	var ok := true
	for episode in [0,1]:
		game.episode = episode
		game.launch()
		for capture in captures: capture.clear_buffer()
		await create_timer(1.65).timeout
		for capture in captures:
			var peak := 0.
			for frame in capture.get_buffer(capture.get_frames_available()):
				peak = maxf(peak,frame.abs().x)
			print(episode," ",AudioServer.get_driver_name()," peak ",peak)
			ok = ok and peak>.001 and peak<1.
		ok = ok and director.score.volume_db==-26.
		director.stop(false)
	game.queue_free()
	await create_timer(.3).timeout
	quit(0 if ok else 1)
