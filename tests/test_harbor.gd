extends SceneTree
func _initialize() -> void:
	go.call_deferred()
func go() -> void:
	var scene = load("res://stories/curfew/Curfew.tscn").instantiate()
	root.add_child(scene)
	scene.begin()
	var ok:bool = scene.scenery.size()==10 and scene.sound.samples.size()==5
	ok = ok and scene.sun.light_energy < .3 and scene.clock.text=="8:53:00 PM"
	scene.update_story(89)
	ok = ok and scene.kitchen.visible and scene.clock.text.begins_with("8:59:")
	scene.update_story(1)
	ok = ok and scene.clock.text=="9:00:00 PM" and scene.state==2
	scene.sound.toggle()
	ok = ok and scene.sound.muted
	scene.sound.toggle()
	scene.begin()
	ok = ok and scene.left==90 and scene.kitchen.visible
	print("Harbor props, night, curfew, mute and reset: ",ok)
	quit(0 if ok else 1)
