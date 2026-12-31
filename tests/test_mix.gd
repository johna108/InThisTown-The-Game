extends SceneTree
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var capture := AudioEffectCapture.new()
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(0,capture)
	var sound := preload("res://shared/scripts/harbor_audio.gd").new()
	root.add_child(sound)
	await create_timer(.45).timeout
	var peak := 0.
	for sample in capture.get_buffer(capture.get_frames_available()):
		peak = maxf(peak,sample.abs().x)
	print("Surf mix peak ",peak," driver ",AudioServer.get_driver_name())
	sound.queue_free()
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	await create_timer(.16).timeout
	quit(0 if peak>0 and peak<1 else 1)
